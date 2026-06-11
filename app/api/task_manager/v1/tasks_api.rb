module TaskManager
  module V1
    class TasksAPI < Grape::API
      helpers do
        def project
          @project ||= policy_scope(Project).find(params[:project_id])
        end

        def task
          @task ||= policy_scope(project.tasks).find(params[:id])
        end
      end

      resource :projects do
        route_param :project_id, type: Integer do
          resource :tasks do
            desc "List accessible tasks in a project"
            params do
              optional :status, type: String, values: Task.statuses.keys
              optional :assignee_id, type: Integer
              optional :page, type: Integer, values: ->(value) { value.positive? }
              optional :per_page, type: Integer, values: 1..100
            end
            get do
              authorize!(project, :show?)
              scope = policy_scope(project.tasks).includes(:assignee)
              scope = scope.where(status: params[:status]) if params[:status]
              scope = scope.where(assignee_id: params[:assignee_id]) if params[:assignee_id]
              render_collection(scope, TaskSerializer)
            end

            desc "Create a task"
            params do
              requires :task, type: Hash do
                requires :title, type: String
                optional :description, type: String
                optional :status, type: String, values: Task.statuses.keys
                optional :due_date, type: Date
                optional :assignee_id, type: Integer
              end
            end
            post do
              authorize!(project.tasks.new, :create?)
              result = Tasks::CreateService.call(
                project: project,
                attributes: declared(params, include_missing: false)[:task]
              )

              if result.success?
                render_record(result.task, TaskSerializer, 201)
              else
                render_service_errors(result)
              end
            end

            route_param :id, type: Integer do
              desc "Get a task"
              get do
                authorize!(task, :show?)
                render_record(task, TaskSerializer)
              end

              desc "Update a task"
              params do
                requires :task, type: Hash do
                  optional :title, type: String
                  optional :description, type: String
                  optional :status, type: String, values: Task.statuses.keys
                  optional :due_date, type: Date
                  optional :assignee_id, type: Integer
                end
              end
              patch do
                authorize!(task, :update?)
                result = Tasks::UpdateService.call(
                  task: task,
                  attributes: declared(params, include_missing: false)[:task]
                )

                if result.success?
                  render_record(result.task, TaskSerializer)
                else
                  render_service_errors(result)
                end
              end

              desc "Delete a task"
              delete do
                authorize!(task, :destroy?)
                task.destroy!
                status 204
                body false
              end

              desc "Update task status"
              params do
                requires :status, type: String, values: Task.statuses.keys
              end
              patch :status do
                authorize!(task, :update_status?)
                result = Tasks::UpdateStatusService.call(task: task, status: params[:status])

                if result.success?
                  render_record(result.task, TaskSerializer)
                else
                  render_service_errors(result)
                end
              end
            end
          end
        end
      end
    end
  end
end
