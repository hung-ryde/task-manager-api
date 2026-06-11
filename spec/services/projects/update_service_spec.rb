require "rails_helper"

RSpec.describe Projects::UpdateService do
  describe ".call" do
    context "with valid attributes" do
      let(:project) { create(:project) }

      it "updates the project" do
        service = described_class.call(project: project, attributes: { name: "Updated" })

        expect(service).to be_success
        expect(service.project.reload.name).to eq("Updated")
      end
    end

    context "with invalid attributes" do
      let(:project) { create(:project) }

      it "returns the model errors" do
        service = described_class.call(project: project, attributes: { name: "" })

        expect(service).not_to be_success
        expect(service.errors.map(&:attribute)).to include(:name)
      end
    end
  end
end
