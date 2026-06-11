require "rails_helper"

RSpec.describe Project do
  describe "validations" do
    context "without a name" do
      subject(:project) { build(:project, name: nil) }

      it "is invalid" do
        expect(project).not_to be_valid
        expect(project.errors[:name]).to be_present
      end
    end
  end

  describe "#destroy" do
    context "when the project has tasks" do
      let(:project) { create(:project) }

      before do
        create(:task, project: project)
      end

      it "deletes its tasks" do
        expect { project.destroy! }.to change(Task, :count).by(-1)
      end
    end
  end
end
