module TaskManager
  module V1
    class API < Grape::API
      prefix :v1

      mount UsersAPI
      mount ProjectsAPI
      mount TasksAPI
    end
  end
end
