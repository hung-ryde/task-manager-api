module TaskManager
  module V1
    class ProjectsAPI < Grape::API
      helpers do
        def project
          @project ||= policy_scope(Project).find(params[:id])
        end
      end

      resource :projects do
        desc "List accessible projects"
        params do
          optional :page, type: Integer, values: ->(value) { value.positive? }
          optional :per_page, type: Integer, values: 1..100
        end
        get do
          authorize!(Project, :index?)
          render_collection(policy_scope(Project).includes(:owner), ProjectSerializer)
        end

        desc "Create a project"
        params do
          requires :project, type: Hash do
            requires :name, type: String
            optional :description, type: String
          end
        end
        post do
          authorize!(Project, :create?)
          result = Projects::CreateService.call(
            owner: current_user,
            attributes: declared(params, include_missing: false)[:project]
          )

          if result.success?
            render_record(result.project, ProjectSerializer, 201)
          else
            render_service_errors(result)
          end
        end

        route_param :id, type: Integer do
          desc "Get a project"
          get do
            authorize!(project, :show?)
            render_record(project, ProjectSerializer)
          end

          desc "Update a project"
          params do
            requires :project, type: Hash do
              optional :name, type: String
              optional :description, type: String
            end
          end
          patch do
            authorize!(project, :update?)
            result = Projects::UpdateService.call(
              project: project,
              attributes: declared(params, include_missing: false)[:project]
            )

            if result.success?
              render_record(result.project, ProjectSerializer)
            else
              render_service_errors(result)
            end
          end

          desc "Delete a project"
          delete do
            authorize!(project, :destroy?)
            project.destroy!
            status 204
            body false
          end
        end
      end
    end
  end
end
