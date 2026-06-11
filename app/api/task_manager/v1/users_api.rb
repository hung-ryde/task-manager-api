module TaskManager
  module V1
    class UsersAPI < Grape::API
      resource :users do
        desc "List users available for task assignment"
        params do
          optional :page, type: Integer, values: ->(value) { value.positive? }
          optional :per_page, type: Integer, values: 1..100
        end
        get do
          authorize!(User, :index?)
          render_collection(policy_scope(User), UserSerializer)
        end
      end
    end
  end
end
