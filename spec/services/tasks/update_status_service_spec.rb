require "rails_helper"

RSpec.describe Tasks::UpdateStatusService do
  describe ".call" do
    context "with a valid status" do
      let(:task) { create(:task) }

      it "updates the task and returns a successful result" do
        result = described_class.call(task: task, status: "done")

        expect(result).to be_a(described_class)
        expect(result).to be_success
        expect(task.reload).to be_done
      end
    end

    context "with an invalid status" do
      let(:task) { create(:task) }

      it "raises an argument error" do
        expect {
          described_class.call(task: task, status: "unknown")
        }.to raise_error(ArgumentError)
      end
    end
  end
end
