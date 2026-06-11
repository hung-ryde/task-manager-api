require "rails_helper"

RSpec.describe Tasks::UpdateService do
  describe ".call" do
    context "with valid attributes" do
      let(:task) { create(:task) }

      it "updates the task" do
        service = described_class.call(task: task, attributes: { title: "Updated" })

        expect(service).to be_success
        expect(service.task.reload.title).to eq("Updated")
      end
    end

    context "with invalid attributes" do
      let(:task) { create(:task) }

      it "returns the model errors" do
        service = described_class.call(task: task, attributes: { title: "" })

        expect(service).not_to be_success
        expect(service.errors.map(&:attribute)).to include(:title)
      end
    end
  end
end
