require "rails_helper"

RSpec.describe ApplicationPolicy do
  describe ".new" do
    context "without a user" do
      it "raises an authorization error" do
        expect {
          described_class.new(nil, Object.new)
        }.to raise_error(Pundit::NotAuthorizedError, "authentication required")
      end
    end
  end

  describe described_class::Scope do
    context "without a user" do
      it "raises an authorization error" do
        expect {
          described_class.new(nil, Object)
        }.to raise_error(Pundit::NotAuthorizedError, "authentication required")
      end
    end
  end
end
