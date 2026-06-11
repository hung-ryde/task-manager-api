require "rails_helper"

RSpec.describe User do
  describe ".authenticate_token" do
    context "with a valid token" do
      let(:token) { "secret-token" }
      let(:user) { create(:user, email: "  PERSON@Example.COM ", token: token) }

      it "normalizes the email and finds the user by token digest" do
        expect(user.email).to eq("person@example.com")
        expect(described_class.authenticate_token(token)).to eq(user)
      end
    end

    context "with an invalid token" do
      it "returns nil" do
        expect(described_class.authenticate_token("wrong-token")).to be_nil
      end
    end
  end

  describe "#destroy" do
    context "when the user owns a project" do
      let(:user) { create(:user) }

      before do
        create(:project, owner: user)
      end

      it "does not delete the user" do
        expect(user.destroy).to be(false)
        expect(user.errors[:base]).to be_present
      end
    end
  end
end
