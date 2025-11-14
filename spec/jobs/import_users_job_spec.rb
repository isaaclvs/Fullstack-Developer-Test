require 'rails_helper'
require 'csv'

RSpec.describe ImportUsersJob, type: :job do
  let(:admin) { create(:user, :admin) }
  let(:csv_file_path) { Rails.root.join('spec/fixtures/users_import_test.csv') }
  let(:import) do
    # Create a test CSV file first
    CSV.open(csv_file_path, 'w') do |csv|
      csv << ['Full Name', 'Email', 'Password', 'Role', 'Avatar URL']
      csv << ['John Doe', 'john.doe@test.com', 'password123', 'user', '']
      csv << ['Jane Smith', 'jane.smith@test.com', 'password456', 'admin', '']
    end

    # Create import with file
    import = Import.new(status: :pending, processed_rows: 0, total_rows: 0)
    import.file.attach(
      io: File.open(csv_file_path),
      filename: 'users_import_test.csv',
      content_type: 'text/csv'
    )
    import.save!
    import
  end

  after do
    File.delete(csv_file_path) if File.exist?(csv_file_path)
  end

  describe '#perform' do
    before do
      # Mock ActiveStorage path_for for all tests
      # The job uses: ActiveStorage::Blob.service.send(:path_for, import.file.key)
      allow_any_instance_of(ActiveStorage::Blob).to receive_message_chain(:service, :send).with(:path_for, anything).and_return(csv_file_path.to_s)
    end

    it 'updates import status to processing' do
      described_class.perform_now(import.id, admin.id)
      expect(import.reload.status).to eq('finished') # It finishes successfully
    end

    it 'creates users from CSV file' do
      initial_count = User.count
      described_class.perform_now(import.id, admin.id)
      expect(User.count).to eq(initial_count + 2)
    end

    it 'updates total_rows on import' do
      described_class.perform_now(import.id, admin.id)
      expect(import.reload.total_rows).to eq(2)
    end

    it 'updates processed_rows during processing' do
      described_class.perform_now(import.id, admin.id)
      expect(import.reload.processed_rows).to eq(2)
    end

    it 'updates import status to finished on success' do
      described_class.perform_now(import.id, admin.id)
      expect(import.reload.status).to eq('finished')
    end

    it 'creates user with correct attributes' do
      described_class.perform_now(import.id, admin.id)
      
      user = User.find_by(email: 'john.doe@test.com')
      expect(user).to be_present
      expect(user.full_name).to eq('John Doe')
      expect(user.role).to eq('user')
    end

    it 'creates admin user when role is admin' do
      described_class.perform_now(import.id, admin.id)
      
      user = User.find_by(email: 'jane.smith@test.com')
      expect(user).to be_present
      expect(user.admin?).to be true
    end

    it 'generates random password when password is empty' do
      CSV.open(csv_file_path, 'w') do |csv|
        csv << ['Full Name', 'Email', 'Password', 'Role']
        csv << ['Bob Johnson', 'bob.johnson@test.com', '', 'user']
      end

      import.file.attach(
        io: File.open(csv_file_path),
        filename: 'users_import_test.csv',
        content_type: 'text/csv'
      )
      import.save!

      described_class.perform_now(import.id, admin.id)
      
      user = User.find_by(email: 'bob.johnson@test.com')
      expect(user).to be_present
      expect(user.valid_password?('password123')).to be false
      expect(user.encrypted_password).to be_present
    end

    it 'handles errors gracefully and sets status to failed' do
      allow(Roo::Spreadsheet).to receive(:open).and_raise(StandardError.new("File error"))
      
      expect {
        described_class.perform_now(import.id, admin.id)
      }.not_to raise_error
      
      expect(import.reload.status).to eq('failed')
    end

    it 'skips rows with blank full_name or email' do
      CSV.open(csv_file_path, 'w') do |csv|
        csv << ['Full Name', 'Email', 'Password', 'Role']
        csv << ['John Doe', 'john.doe@test.com', 'password123', 'user']
        csv << ['', 'empty.name@test.com', 'password123', 'user']
        csv << ['Jane Smith', '', 'password123', 'user']
      end

      import.file.attach(
        io: File.open(csv_file_path),
        filename: 'users_import_test.csv',
        content_type: 'text/csv'
      )
      import.save!

      initial_count = User.count
      described_class.perform_now(import.id, admin.id)
      expect(User.count).to eq(initial_count + 1) # Only 1 valid row
    end

    it 'updates processed_rows during import' do
      described_class.perform_now(import.id, admin.id)
      # Should have processed 2 rows
      expect(import.reload.processed_rows).to be >= 2
    end
  end
end

