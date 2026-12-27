module Authentication
  extend ActiveSupport::Concern

  AUTHENTICATION_HEADER_KEY = "Authentication".freeze

  included do
    helper_method :current_user, :logged_in?
  end

  protected
    def authenticate_user
      deny_access unless current_user
    end

    def access_denied
      respond_to do |format|
        format.html { deny_any_format } # First, so it's the default for `Accept: */*`.
        format.opengraph { deny_opengraph_format }
        format.any { deny_any_format }
      end
    end

    def deny_any_format
      render_error Views::Errors::Unauthorized.new, status: :unauthorized
    end

    def deny_opengraph_format
      render Views::Errors::Unauthorized::Preview.new, layout: false
    end

  private
    def logged_in?
      current_user
    end

    def current_user=(user)
      session[:user_id] = user.id
    end

    def current_user
      # TODO: Use Warden so I can better deal with multiple strategies
      @current_user ||= user_from_session_id
    end

    def user_from_session_id
      return unless session.key? :user_id

      User.find_by_id(session[:user_id])
    end



    def deny_access
      session[:access_denied_url] = request.url
      access_denied
    end

    def access_denied_url
      session[:access_denied_url]
    end


end