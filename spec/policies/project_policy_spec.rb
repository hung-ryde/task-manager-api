require "rails_helper"

RSpec.describe ProjectPolicy do
  describe "permissions" do
    context "when the user owns the project" do
      let(:owner) { create(:user) }
      let(:project) { create(:project, owner: owner) }

      it "allows the user to manage the project" do
        policy = described_class.new(owner, project)

        expect(policy).to be_update
        expect(policy).to be_destroy
      end
    end

    context "when the user is an admin" do
      let(:admin) { create(:user, :admin) }
      let(:project) { create(:project) }

      it "allows the user to manage the project" do
        policy = described_class.new(admin, project)

        expect(policy).to be_update
        expect(policy).to be_destroy
      end
    end

    context "when the user is assigned to a project task" do
      let(:assignee) { create(:user) }
      let(:project) { create(:project) }

      before do
        create(:task, project: project, assignee: assignee)
      end

      it "allows the user to view but not manage the project" do
        policy = described_class.new(assignee, project)

        expect(policy).to be_show
        expect(policy).not_to be_update
      end
    end
  end

  describe described_class::Scope do
    context "when the user is an admin" do
      let(:admin) { create(:user, :admin) }
      let!(:project) { create(:project) }

      it "includes every project" do
        expect(described_class.new(admin, Project).resolve).to include(project)
      end
    end

    context "when the user is unrelated to the project" do
      let(:user) { create(:user) }
      let!(:project) { create(:project) }

      it "excludes the project" do
        expect(described_class.new(user, Project).resolve).not_to include(project)
      end
    end
  end
end
