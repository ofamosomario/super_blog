# frozen_string_literal: true

module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_authentication
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action(:require_authentication, **options)
    end
  end

  private

    def require_authentication
      resume_session || request_authentication
    end

    def resume_session
      Current.session ||= find_session_by_token
      Current.user ||= Current.session&.user
    end

    def find_session_by_token
      raw_auth =
        request.get_header("HTTP_AUTHORIZATION") ||
        request.headers["Authorization"] ||
        request.authorization

      token = raw_auth.to_s.split(/\s+/).last
      return nil if token.blank?

      return render(json: { error: "Authorization token is missing" }, status: :unauthorized) if token.nil?

      session = Session.find_by(token: token)

      return render(json: { error: "Invalid authorization token" }, status: :unauthorized) if session.nil?

      session
    end

    def request_authentication
      session[:return_to_after_authenticating] = request.url
      redirect_to(new_session_path)
    end

    def after_authentication_url
      session.delete(:return_to_after_authenticating) || root_url
    end

    def start_new_session_for(user)
      user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip).tap do |session|
        Current.session = session
      end
    end

    def terminate_session
      Current.session.destroy
      cookies.delete(:session_id)
    end

    def optional_authentication
      resume_session
    end
end
