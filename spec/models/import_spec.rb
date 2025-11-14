require "rails_helper"

RSpec.describe Import, type: :model do
  describe "associations" do
    it { is_expected.to have_one_attached(:file) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:file) }
  end

  describe "enums" do
    it do
      is_expected.to define_enum_for(:status)
        .with_values(pending: 0, processing: 1, finished: 2, failed: 3)
    end
  end

  describe "callbacks" do
    context "when initializing a new record" do
      let(:import) { described_class.new }

      it "sets status to pending by default" do
        expect(import.status).to eq("pending")
      end

      it "sets processed_rows to 0 by default" do
        expect(import.processed_rows).to eq(0)
      end

      it "sets total_rows to 0 by default" do
        expect(import.total_rows).to eq(0)
      end
    end

    context "when a record already exists" do
      let!(:import) do
        described_class.create!(
          status: :processing,
          processed_rows: 5,
          total_rows: 10,
          file: fixture_file_upload(Rails.root.join("spec/fixtures/files/ruby.jpg"), "image/jpeg")
        )
      end

      it "does not override existing attributes" do
        expect(import.status).to eq("processing")
        expect(import.processed_rows).to eq(5)
        expect(import.total_rows).to eq(10)
      end
    end
  end
end
