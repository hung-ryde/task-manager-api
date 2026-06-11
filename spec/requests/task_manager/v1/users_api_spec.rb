require "rails_helper"

RSpec.describe TaskManager::V1::UsersAPI, type: :request do
  describe "GET /api/v1/users" do
    context "with authenticated users" do
      let(:token) { "member-token" }
      let!(:current_user) { create(:user, name: "Zoe", token: token) }
      let!(:other_user) { create(:user, name: "Amy") }

      it "returns users ordered by name" do
        get "/api/v1/users", headers: auth_headers(token)

        expect(response).to have_http_status(:ok)
        returned_ids = response.parsed_body["data"].pluck("id")
          .select { |id| id.in?([ current_user.id, other_user.id ]) }
        expect(returned_ids).to eq([ other_user.id, current_user.id ])
      end
    end
  end
end
