class ApplicationController < ActionController::API
  before_action :authenticate_request!

  private

  # Decodifica el JWT en cada petición y asigna @current_user
  def authenticate_request!
    token = request.headers["Authorization"]&.split(" ")&.last
    return render_unauthorized unless token

    begin
      payload = JwtService.decode(token)
      @current_user = User.find(payload["user_id"])
    rescue JWT::DecodeError, ActiveRecord::RecordNotFound
      render_unauthorized
    end
  end

  def render_unauthorized
    render json: { error: "No autorizado" }, status: :unauthorized
  end
end
