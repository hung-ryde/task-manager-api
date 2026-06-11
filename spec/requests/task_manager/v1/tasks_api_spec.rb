require "rails_helper"

RSpec.describe TaskManager::V1::TasksAPI, type: :request do
  describe "GET /api/v1/projects/:project_id/tasks" do
    context "without filters" do
      let(:owner_token) { "owner-token" }
      let(:owner) { create(:user, token: owner_token) }
      let(:project) { create(:project, owner: owner) }
      let!(:task) { create(:task, project: project) }

      it "returns all accessible project tasks" do
        get "/api/v1/projects/#{project.id}/tasks",
          headers: auth_headers(owner_token)

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["data"].pluck("id")).to eq([ task.id ])
      end
    end

    context "with status and assignee filters" do
      let(:owner_token) { "owner-token" }
      let(:owner) { create(:user, token: owner_token) }
      let(:assignee) { create(:user) }
      let(:project) { create(:project, owner: owner) }
      let!(:matching_task) do
        create(:task, :assigned, project: project, assignee: assignee, status: :in_progress)
      end

      before do
        create(:task, project: project, status: :todo)
      end

      it "returns only matching tasks" do
        get "/api/v1/projects/#{project.id}/tasks",
          params: { status: "in_progress", assignee_id: assignee.id },
          headers: auth_headers(owner_token)

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["data"].pluck("id")).to eq([ matching_task.id ])
      end
    end
  end

  describe "POST /api/v1/projects/:project_id/tasks" do
    context "when the user owns the project" do
      let(:owner_token) { "owner-token" }
      let(:owner) { create(:user, token: owner_token) }
      let(:assignee) { create(:user) }
      let(:project) { create(:project, owner: owner) }

      it "creates a task" do
        post "/api/v1/projects/#{project.id}/tasks",
          params: { task: { title: "New task", assignee_id: assignee.id } },
          headers: auth_headers(owner_token),
          as: :json

        expect(response).to have_http_status(:created)
        expect(response.parsed_body.dig("data", "title")).to eq("New task")
      end
    end

    context "with invalid attributes" do
      let(:owner_token) { "owner-token" }
      let(:owner) { create(:user, token: owner_token) }
      let(:project) { create(:project, owner: owner) }

      it "returns validation errors" do
        post "/api/v1/projects/#{project.id}/tasks",
          params: { task: { title: "" } },
          headers: auth_headers(owner_token),
          as: :json

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["error"]).to eq("validation_failed")
      end
    end
  end

  describe "PATCH /api/v1/projects/:project_id/tasks/:id/status" do
    context "when the user is the assignee" do
      let(:assignee_token) { "assignee-token" }
      let(:assignee) { create(:user, token: assignee_token) }
      let(:task) { create(:task, assignee: assignee) }

      it "updates the status" do
        patch "/api/v1/projects/#{task.project_id}/tasks/#{task.id}/status",
          params: { status: "done" },
          headers: auth_headers(assignee_token),
          as: :json

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body.dig("data", "status")).to eq("done")
      end
    end
  end

  describe "PATCH /api/v1/projects/:project_id/tasks/:id" do
    context "when the user is only the assignee" do
      let(:assignee_token) { "assignee-token" }
      let(:assignee) { create(:user, token: assignee_token) }
      let(:task) { create(:task, assignee: assignee) }

      it "forbids general updates" do
        patch "/api/v1/projects/#{task.project_id}/tasks/#{task.id}",
          params: { task: { title: "Not allowed" } },
          headers: auth_headers(assignee_token),
          as: :json

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
