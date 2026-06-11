require "rails_helper"

RSpec.describe TaskManager::BaseAPI, type: :request do
  describe "authentication" do
    context "without a bearer token" do
      it "rejects the request" do
        get "/api/v1/projects"

        expect(response).to have_http_status(:unauthorized)
        expect(response.parsed_body["error"]).to eq("unauthorized")
      end
    end

    context "with an invalid bearer token" do
      it "rejects the request" do
        get "/api/v1/projects", headers: auth_headers("invalid-token")

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
