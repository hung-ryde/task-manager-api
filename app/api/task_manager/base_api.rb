module TaskManager
  class BaseAPI < Grape::API
    format :json

    helpers do
      def current_user
        @current_user ||= User.authenticate_token(bearer_token)
      end

      def authenticate!
        return if current_user

        error!({ error: "unauthorized", message: "A valid bearer token is required" }, 401)
      end

      def authorize!(record, query)
        policy = Pundit.policy!(current_user, record)
        raise Pundit::NotAuthorizedError, query.to_s unless policy.public_send(query)
      end

      def policy_scope(scope)
        Pundit.policy_scope!(current_user, scope)
      end

      def serialize(resource, serializer)
        options = { adapter: :attributes }
        if resource.respond_to?(:to_ary)
          options[:each_serializer] = serializer
        else
          options[:serializer] = serializer
        end
        ActiveModelSerializers::SerializableResource.new(resource, options).as_json
      end

      def render_record(record, serializer, status_code = 200)
        status status_code
        { data: serialize(record, serializer) }
      end

      def render_collection(scope, serializer)
        page = [ params.fetch(:page, 1).to_i, 1 ].max
        per_page = params.fetch(:per_page, 20).to_i.clamp(1, 100)
        total = scope.count
        records = scope.offset((page - 1) * per_page).limit(per_page)

        {
          data: serialize(records, serializer),
          meta: {
            page: page,
            per_page: per_page,
            total: total,
            total_pages: (total.to_f / per_page).ceil
          }
        }
      end

      def render_service_errors(result)
        error!(
          {
            error: "validation_failed",
            errors: result.errors.map { |error| { field: error.attribute, message: error.message } }
          },
          422
        )
      end

      def bearer_token
        authorization = headers["Authorization"].to_s
        authorization[/\ABearer\s+(.+)\z/i, 1]
      end
    end

    rescue_from Pundit::NotAuthorizedError do
      error!({ error: "forbidden", message: "You are not allowed to perform this action" }, 403)
    end

    rescue_from ActiveRecord::RecordNotFound do
      error!({ error: "not_found", message: "The requested resource was not found" }, 404)
    end

    rescue_from ActiveRecord::InvalidForeignKey do
      error!({ error: "validation_failed", message: "A referenced record does not exist" }, 422)
    end

    rescue_from Grape::Exceptions::ValidationErrors do |error|
      details = error.errors.flat_map do |fields, messages|
        messages.map { |message| { field: fields.join("."), message: message } }
      end
      error!({ error: "invalid_parameters", errors: details }, 400)
    end

    before { authenticate! }
  end
end
