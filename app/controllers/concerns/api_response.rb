module ApiResponse
  extend ActiveSupport::Concern

  included do
    rescue_from StandardError, with: :internal_server_error
    rescue_from ActiveRecord::RecordNotFound, with: :not_found
    rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
    rescue_from ActionController::ParameterMissing, with: :unprocessable_entity
    rescue_from ActionController::BadRequest, with: :bad_request
  end

  def render_success(data = nil, meta: {}, status: :ok)
    render json: { status: 'success', data:, meta: }, status:
  end

  def not_found(exception = nil, message: 'error')
    message = exception.message if exception
    render json: { status: 'error', message:, backtrace: exception&.backtrace&.slice(0, 15) || [] }, status: :not_found
  end

  def unprocessable_entity(exception = nil, message: 'error')
    message = exception.message if exception
    render json: { status: 'error', message:, backtrace: exception&.backtrace&.slice(0, 15) || [] }, status: :unprocessable_entity
  end

  def bad_request(exception = nil, message: 'error')
    message = exception.message if exception
    render json: { status: 'error', message:, backtrace: exception&.backtrace&.slice(0, 15) || [] }, status: :bad_request
  end

  def forbidden(exception = nil, message: 'error')
    message = exception.message if exception
    render json: { status: 'error', message:, backtrace: exception&.backtrace&.slice(0, 15) || [] }, status: :forbidden
  end

  def unauthorized(exception = nil, message: 'error')
    message = exception.message if exception
    render json: { status: 'error', message:, backtrace: exception&.backtrace&.slice(0, 15) || [] }, status: :unauthorized
  end

  def internal_server_error(exception = nil, message: 'error')
    message = exception.message if exception
    render json: { status: 'error', message:, backtrace: exception&.backtrace&.slice(0, 15) || [] }, status: :internal_server_error
  end
end
