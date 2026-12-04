class DiscoveryController < ApplicationController
  before_action :authenticate_user!

  def create
    content = params[:content].to_s.strip

    if content.blank? || content.length > 1000
      redirect_to root_path,
                  alert: "Please enter a valid message.",
                  status: :see_other
      return
    end

    history = discovery_history
    details = discovery_details

    draft = current_user.trips.build(
      details.merge("destination" => "Undecided")
    )

    extracted_details = TripDetailsService.new(draft).extract(content)

    draft.assign_attributes(extracted_details)

    if draft.valid?
      details = draft.attributes
                     .slice(*TripDetailsService::ALLOWED_FIELDS)
                     .compact
                     .as_json
    end

    response = DiscoveryAssistantService.new(
      history,
      trip_details: details
    ).reply(content)

    recommendations = response.scan(
      /\[\[DESTINATION:([^\]|]+)\|(\d+)\]\]/
    ).filter_map do |destination, duration|
      days = duration.to_i

      next unless days.between?(1, 30)

      {
        "destination" => destination.strip.truncate(100),
        "duration" => days
      }
    end

    clean_response = response.gsub(
      /\[\[DESTINATION:[^\]]+\]\]/,
      ""
    ).strip

    history << {
      "role" => "user",
      "content" => content
    }

    history << {
      "role" => "assistant",
      "content" => clean_response.truncate(1200)
    }

    session[:discovery_user_id] = current_user.id
    session[:discovery_messages] = history.last(2)
    session[:discovery_recommendations] = recommendations.first(3)
    session[:discovery_trip_details] = details

    redirect_to root_path(anchor: "discovery-chat"),
                status: :see_other

  rescue StandardError => e
    Rails.logger.warn("DiscoveryAssistant: #{e.class}")

    redirect_to root_path(anchor: "discovery-chat"),
                alert: "RotaDex could not respond. Please try again.",
                status: :see_other
  end

  def explore
    destination = params[:destination].to_s.strip

    recommendation = discovery_recommendations.find do |item|
      item["destination"] == destination
    end

    unless recommendation
      redirect_to root_path(anchor: "discovery-chat"),
                  alert: "Please select a valid destination.",
                  status: :see_other
      return
    end

    context = discovery_history.map do |message|
      "#{message['role']}: #{message['content']}"
    end.join("\n")

    context += "\nSuggested duration: #{recommendation['duration']} days."
    context += "\nSelected destination: #{destination}."

    Trip.transaction do
      @trip = current_user.trips.create!(
        discovery_details.merge(
          "destination" => destination
        )
      )

      @chat = @trip.chats.create!(
        title: destination
      )
    end

    DestinationImageJob.perform_later(@trip.id)

    begin
      TravelAssistantService.new(@chat).start(
        discovery_context: context
      )
    rescue StandardError => e
      Rails.logger.warn("Discovery exploration: #{e.class}")

      flash[:alert] = "Initial recommendations could not be loaded. You can continue in the chat."
    end

    clear_discovery_session

    redirect_to chat_path(@chat), status: :see_other
  end

  def destroy
    clear_discovery_session

    redirect_to root_path(anchor: "discovery-chat"),
                status: :see_other
  end

  private

  def discovery_history
    return [] unless session[:discovery_user_id] == current_user.id

    session[:discovery_messages] || []
  end

  def discovery_recommendations
    return [] unless session[:discovery_user_id] == current_user.id

    session[:discovery_recommendations] || []
  end

  def discovery_details
    return {} unless session[:discovery_user_id] == current_user.id

    (session[:discovery_trip_details] || {})
      .slice(*TripDetailsService::ALLOWED_FIELDS)
  end

  def clear_discovery_session
    session.delete(:discovery_user_id)
    session.delete(:discovery_messages)
    session.delete(:discovery_recommendations)
    session.delete(:discovery_trip_details)
  end
end
