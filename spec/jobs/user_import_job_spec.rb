require 'rails_helper'
require 'csv'

RSpec.describe UserImportJob, type: :job do
  let(:admin) { create(:user, :admin) }
  let(:csv_file_path) { Rails.root.join('spec/fixtures/users_import_test.csv') }
  
  before do
    # Create a test CSV file
    CSV.open(csv_file_path, 'w', write_headers: false) do |csv|
      csv << ['Full Name', 'Email', 'Password', 'Role', 'Avatar URL']
      csv << ['John Doe', 'john.doe@test.com', 'password123', 'user', 'https://example.com/avatar1.jpg']
      csv << ['Jane Smith', 'jane.smith@test.com', 'password456', 'admin', '']
      csv << ['Bob Johnson', 'bob.johnson@test.com', '', 'user', 'https://example.com/avatar2.jpg']
      csv << ['Alice Williams', 'alice.williams@test.com', 'password789', 'user', '']
    end
  end

  after do
    File.delete(csv_file_path) if File.exist?(csv_file_path)
  end

  describe '#perform' do
    it 'creates users from CSV file' do
      # Ensure admin is created before counting
      admin_user = admin
      initial_count = User.count
      described_class.perform_now(csv_file_path.to_s, admin_user.id)
      # CSV has 4 data rows (excluding header)
      created_users = User.count - initial_count
      expect(created_users).to eq(4)
    end

    it 'creates user with correct attributes' do
      described_class.perform_now(csv_file_path.to_s, admin.id)
      
      user = User.find_by(email: 'john.doe@test.com')
      expect(user).to be_present
      expect(user.full_name).to eq('John Doe')
      expect(user.role).to eq('user')
      expect(user.avatar_image).to eq('https://example.com/avatar1.jpg')
      expect(user.valid_password?('password123')).to be true
    end

    it 'creates admin user when role is admin' do
      described_class.perform_now(csv_file_path.to_s, admin.id)
      
      user = User.find_by(email: 'jane.smith@test.com')
      expect(user).to be_present
      expect(user.admin?).to be true
    end

    it 'generates random password when password is empty' do
      described_class.perform_now(csv_file_path.to_s, admin.id)
      
      user = User.find_by(email: 'bob.johnson@test.com')
      expect(user).to be_present
      expect(user.valid_password?('password123')).to be false
      expect(user.encrypted_password).to be_present
    end

    it 'updates existing user if email already exists' do
      admin_user = admin # Ensure admin is created
      existing_user = create(:user, email: 'john.doe@test.com', full_name: 'Old Name')
      initial_count = User.count
      
      described_class.perform_now(csv_file_path.to_s, admin_user.id)
      
      expect(User.count).to eq(initial_count + 3) # Only 3 new users, 1 updated
      existing_user.reload
      expect(existing_user.full_name).to eq('John Doe')
    end

    it 'skips rows with blank full_name or email' do
      admin_user = admin # Ensure admin is created
      CSV.open(csv_file_path, 'w') do |csv|
        csv << ['Full Name', 'Email', 'Password', 'Role', 'Avatar URL']
        csv << ['John Doe', 'john.doe@test.com', 'password123', 'user', '']
        csv << ['', 'empty.name@test.com', 'password123', 'user', '']
        csv << ['Jane Smith', '', 'password123', 'user', '']
        csv << ['Bob Johnson', 'bob.johnson@test.com', 'password123', 'user', '']
      end

      initial_count = User.count
      described_class.perform_now(csv_file_path.to_s, admin_user.id)
      expect(User.count).to eq(initial_count + 2) # Only 2 valid rows
    end

    it 'handles invalid role and defaults to user' do
      CSV.open(csv_file_path, 'w') do |csv|
        csv << ['Full Name', 'Email', 'Password', 'Role', 'Avatar URL']
        csv << ['John Doe', 'john.doe@test.com', 'password123', 'invalid_role', '']
      end

      described_class.perform_now(csv_file_path.to_s, admin.id)
      
      user = User.find_by(email: 'john.doe@test.com')
      expect(user.role).to eq('user')
    end

    it 'handles empty rows gracefully' do
      admin_user = admin # Ensure admin is created
      CSV.open(csv_file_path, 'w') do |csv|
        csv << ['Full Name', 'Email', 'Password', 'Role', 'Avatar URL']
        csv << ['John Doe', 'john.doe@test.com', 'password123', 'user', '']
        csv << ['', '', '', '', ''] # Empty row
        csv << ['Jane Smith', 'jane.smith@test.com', 'password123', 'user', '']
      end

      initial_count = User.count
      described_class.perform_now(csv_file_path.to_s, admin_user.id)
      expect(User.count).to eq(initial_count + 2) # Only 2 valid rows
    end

    it 'processes all valid rows successfully' do
      admin_user = admin # Ensure admin is created
      initial_count = User.count
      
      described_class.perform_now(csv_file_path.to_s, admin_user.id)
      
      expect(User.count).to eq(initial_count + 4)
    end

    it 'handles file that does not exist gracefully' do
      expect {
        described_class.perform_now('/nonexistent/file.csv', admin.id)
      }.not_to raise_error
    end

    it 'cleans up temporary file after processing' do
      temp_file = Tempfile.new(['test_import', '.csv'])
      temp_file.write("Full Name,Email\nJohn Doe,john@test.com")
      temp_file.close
      
      described_class.perform_now(temp_file.path, admin.id)
      
      expect(File.exist?(temp_file.path)).to be false
    end

    it 'handles validation errors gracefully' do
      admin_user = admin # Ensure admin is created
      CSV.open(csv_file_path, 'w') do |csv|
        csv << ['Full Name', 'Email', 'Password', 'Role', 'Avatar URL']
        csv << ['Jo', 'invalid-email', 'password123', 'user', ''] # Invalid: name too short, invalid email
        csv << ['Valid User', 'valid@test.com', 'password123', 'user', '']
      end

      initial_count = User.count
      described_class.perform_now(csv_file_path.to_s, admin_user.id)
      
      expect(User.count).to eq(initial_count + 1) # Only 1 valid user created
      # Invalid user should not be created
      expect(User.find_by(email: 'invalid-email')).to be_nil
      expect(User.find_by(email: 'valid@test.com')).to be_present
    end
  end
end

