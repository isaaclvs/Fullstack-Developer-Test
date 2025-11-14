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
end

