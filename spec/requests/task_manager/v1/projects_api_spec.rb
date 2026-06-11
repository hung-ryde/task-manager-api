require "rails_helper"

RSpec.describe TaskManager::V1::ProjectsAPI, type: :request do
  describe "GET /api/v1/projects" do
    context "when the user owns a project" do
      let(:token) { "owner-token" }
      let(:owner) { create(:user, token: token) }
      let!(:project) { create(:project, name: "Interview Demo", owner: owner) }

      it "serializes and paginates the project" do
        get "/api/v1/projects", headers: auth_headers(token)

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body.dig("data", 0, "name")).to eq("Interview Demo")
        expect(response.parsed_body.dig("meta", "total")).to eq(1)
      end
    end
  end

  describe "POST /api/v1/projects" do
    context "with valid attributes" do
      let(:token) { "owner-token" }

      before do
        create(:user, token: token)
      end

      it "creates a project" do
        expect {
          post "/api/v1/projects",
            params: { project: { name: "New project" } },
            headers: auth_headers(token),
            as: :json
        }.to change(Project, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end

    context "with invalid attributes" do
      let(:token) { "owner-token" }

      before do
        create(:user, token: token)
      end

      it "returns validation errors" do
        post "/api/v1/projects",
          params: { project: { name: "" } },
          headers: auth_headers(token),
          as: :json

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["error"]).to eq("validation_failed")
      end
    end
  end

  describe "PATCH /api/v1/projects/:id" do
    context "when the user owns the project" do
      let(:token) { "owner-token" }
      let(:owner) { create(:user, token: token) }
      let(:project) { create(:project, owner: owner) }

      it "updates the project" do
        patch "/api/v1/projects/#{project.id}",
          params: { project: { name: "Updated" } },
          headers: auth_headers(token),
          as: :json

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body.dig("data", "name")).to eq("Updated")
      end

      it "returns validation errors" do
        patch "/api/v1/projects/#{project.id}",
          params: { project: { name: "" } },
          headers: auth_headers(token),
          as: :json

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["error"]).to eq("validation_failed")
      end
    end
  end
end
