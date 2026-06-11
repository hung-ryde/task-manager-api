require "rails_helper"

RSpec.describe TaskPolicy do
  describe "permissions" do
    context "when the user is the assignee" do
      let(:assignee) { create(:user) }
      let(:task) { create(:task, assignee: assignee) }

      it "allows status updates but not general updates" do
        policy = described_class.new(assignee, task)

        expect(policy).to be_update_status
        expect(policy).not_to be_update
      end
    end

    context "when the user owns the project" do
      let(:owner) { create(:user) }
      let(:task) { create(:task, project: create(:project, owner: owner)) }

      it "allows the user to manage the task" do
        policy = described_class.new(owner, task)

        expect(policy).to be_update
        expect(policy).to be_destroy
      end
    end
  end

  describe described_class::Scope do
    context "when the user is an admin" do
      let(:admin) { create(:user, :admin) }
      let!(:task) { create(:task) }

      it "includes every task" do
        expect(described_class.new(admin, Task).resolve).to include(task)
      end
    end
  end
end
