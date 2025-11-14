require 'rails_helper'

RSpec.describe "Admin::Users", type: :request do
  let(:admin)  { create(:user, :admin) }
  let(:regular) { create(:user) }

  before do
    sign_in admin
  end

  describe "GET /admin/users" do
    it "blocks non-admins" do
      sign_in regular
      get admin_users_path
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("You are not authorized to perform this action.")
    end

    it "allows admins" do
      get admin_users_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /admin/users" do
    it "allows admin to create a user" do
      post admin_users_path, params: {
        user: {
          full_name: "John Doe",
          email: "new@example.com",
          password: "password123",
          password_confirmation: "password123",
          role: "user"
        }
      }

      expect(User.exists?(email: "new@example.com")).to be true
    end
  end

  describe "PATCH /admin/users/:id" do
    it "allows admin to update user role" do
      user = create(:user)

      patch admin_user_path(user), params: {
        user: { role: "admin" }
      }

      expect(user.reload.admin?).to be true
    end
  end

  describe "PATCH /admin/users/:id" do
    let(:user) { create(:user) }

    it "allows admin to update user role" do
      patch admin_user_path(user), params: {
        user: { role: "admin" }
      }

      expect(user.reload.admin?).to be true
    end

    it "allows admin to upload avatar via ActiveStorage" do
      patch admin_user_path(user), params: {
        user: { avatar: fixture_file_upload(Rails.root.join('spec/fixtures/files/ruby.jpg'), 'image/png') }
      }

      expect(user.reload.avatar).to be_attached
    end

    it "allows admin to set avatar via URL" do
      patch admin_user_path(user), params: {
        user: { avatar_image: "https://example.com/avatar.png" }
      }

      expect(user.reload.avatar_image).to eq("https://example.com/avatar.png")
    end
  end


  describe "DELETE /admin/users/:id" do
    it "allows admin to delete a user" do
      user = create(:user)

      expect {
        delete admin_user_path(user)
      }.to change(User, :count).by(-1)
    end
  end

  describe "POST /admin/users/import" do
    let(:csv_file) { fixture_file_upload(Rails.root.join('spec/fixtures/users_import_example.csv'), 'text/csv') }

    it "allows admin to import users from CSV" do
      expect {
        post import_admin_users_path, params: { file: csv_file }
      }.to have_enqueued_job(UserImportJob)
    end

    it "redirects with success message" do
      post import_admin_users_path, params: { file: csv_file }
      
      expect(response).to redirect_to(admin_users_path)
      expect(flash[:notice]).to include("Import started")
    end

    it "blocks non-admins from importing" do
      sign_in regular
      
      post import_admin_users_path, params: { file: csv_file }
      
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("You are not authorized to perform this action.")
    end

    it "rejects request without file" do
      post import_admin_users_path, params: {}
      
      expect(response).to redirect_to(admin_users_path)
      expect(flash[:alert]).to eq("Please select a file to import.")
    end

    it "rejects invalid file types" do
      invalid_file = fixture_file_upload(Rails.root.join('spec/fixtures/files/ruby.jpg'), 'image/jpeg')
      
      post import_admin_users_path, params: { file: invalid_file }
      
      expect(response).to redirect_to(admin_users_path)
      expect(flash[:alert]).to include("Invalid file type")
    end

    it "accepts CSV files" do
      csv_file = fixture_file_upload(Rails.root.join('spec/fixtures/users_import_example.csv'), 'text/csv')
      
      post import_admin_users_path, params: { file: csv_file }
      
      expect(response).to redirect_to(admin_users_path)
      expect(flash[:notice]).to be_present
    end

    it "accepts files with .xlsx extension" do
      # Create a temporary file with .xlsx extension for testing validation
      xlsx_path = Rails.root.join('tmp', 'test_import.xlsx')
      FileUtils.mkdir_p(File.dirname(xlsx_path))
      File.write(xlsx_path, "test content")
      
      xlsx_file = fixture_file_upload(xlsx_path, 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')
      
      post import_admin_users_path, params: { file: xlsx_file }
      
      # Should accept based on extension
      expect(response).to redirect_to(admin_users_path)
      
      File.delete(xlsx_path) if File.exist?(xlsx_path)
    end
  end
end

