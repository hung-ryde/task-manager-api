require "rails_helper"

RSpec.describe Task do
  describe "status" do
    context "when no status is provided" do
      subject(:task) { described_class.new }

      it "defaults to todo" do
        expect(task).to be_todo
      end
    end
  end

  describe "validations" do
    context "without a title" do
      subject(:task) { build(:task, title: nil) }

      it "is invalid" do
        expect(task).not_to be_valid
        expect(task.errors[:title]).to be_present
      end
    end
  end
end
