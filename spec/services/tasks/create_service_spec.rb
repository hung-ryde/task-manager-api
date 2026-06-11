require "rails_helper"

RSpec.describe Tasks::CreateService do
  describe ".call" do
    context "with valid attributes" do
      let(:project) { create(:project) }

      it "creates a task for the project" do
        service = described_class.call(project: project, attributes: { title: "Demo" })

        expect(service).to be_success
        expect(service.task).to be_persisted
        expect(service.task.project).to eq(project)
      end
    end

    context "with invalid attributes" do
      let(:project) { create(:project) }

      it "returns the model errors" do
        service = described_class.call(project: project, attributes: { title: "" })

        expect(service).not_to be_success
        expect(service.errors.map(&:attribute)).to include(:title)
      end
    end
  end
end
