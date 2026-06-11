require "rails_helper"

RSpec.describe Projects::CreateService do
  describe ".call" do
    context "with valid attributes" do
      let(:owner) { create(:user) }

      it "returns a successful service with the created project" do
        service = described_class.call(owner: owner, attributes: { name: "Demo" })

        expect(service).to be_a(described_class)
        expect(service).to be_success
        expect(service.project).to be_persisted
      end
    end

    context "with invalid attributes" do
      let(:owner) { create(:user) }

      it "returns the model errors" do
        service = described_class.call(owner: owner, attributes: { name: "" })

        expect(service).not_to be_success
        expect(service.errors.map(&:attribute)).to include(:name)
        expect(service.project).not_to be_persisted
      end
    end
  end
end
