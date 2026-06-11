require "rails_helper"

RSpec.describe UserPolicy do
  describe "#index?" do
    context "with an authenticated user" do
      let(:user) { build_stubbed(:user) }

      it "allows access" do
        expect(described_class.new(user, User)).to be_index
      end
    end
  end

  describe described_class::Scope do
    context "with users in arbitrary order" do
      let!(:zoe) { create(:user, name: "Zoe") }
      let!(:amy) { create(:user, name: "Amy") }
      let(:current_user) { create(:user, name: "Current") }

      it "orders users by name" do
        users = User.where(id: [ zoe.id, amy.id, current_user.id ])
        result = described_class.new(current_user, users).resolve

        expect(result).to eq([ amy, current_user, zoe ])
      end
    end
  end
end
