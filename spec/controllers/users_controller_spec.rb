require 'rails_helper'

RSpec.describe UsersController, type: :controller do
  let(:user) { create(:user) }

  before do
    sign_in user
  end

  describe "GET #show" do
    it "returns http success" do
      get :show
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET #edit" do
    it "returns http success" do
      get :edit
      expect(response).to have_http_status(:success)
    end
  end

  describe "PATCH #update" do
    context "with valid params" do
      let(:valid_params) do
        {
          user: {
            full_name: "Updated Name",
            email: user.email
          }
        }
      end

      it "updates the user" do
        patch :update, params: valid_params
        expect(user.reload.full_name).to eq("Updated Name")
      end

      it "redirects to profile path" do
        patch :update, params: valid_params
        expect(response).to redirect_to(profile_path)
      end

      it "sets a success notice" do
        patch :update, params: valid_params
        expect(flash[:notice]).to eq("Profile updated successfully.")
      end
    end

    context "with invalid params" do
      let(:invalid_params) do
        {
          user: {
            full_name: "Jo", # Too short
            email: user.email
          }
        }
      end

      it "does not update the user" do
        original_name = user.full_name
        patch :update, params: invalid_params
        expect(user.reload.full_name).to eq(original_name)
      end

      it "returns unprocessable_entity status" do
        patch :update, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "with password change" do
      let(:password_params) do
        {
          user: {
            password: "newpassword123",
            password_confirmation: "newpassword123"
          }
        }
      end

      it "updates the password" do
        patch :update, params: password_params
        expect(user.reload.valid_password?("newpassword123")).to be true
      end
    end

    context "with avatar upload" do
      let(:avatar_params) do
        {
          user: {
            avatar: fixture_file_upload(Rails.root.join('spec/fixtures/files/ruby.jpg'), 'image/jpeg')
          }
        }
      end

      it "attaches the avatar" do
        patch :update, params: avatar_params
        expect(user.reload.avatar).to be_attached
      end
    end

    context "with avatar URL" do
      let(:avatar_url_params) do
        {
          user: {
            avatar_image: "https://example.com/avatar.jpg"
          }
        }
      end

      it "updates the avatar_image" do
        patch :update, params: avatar_url_params
        expect(user.reload.avatar_image).to eq("https://example.com/avatar.jpg")
      end
    end
  end

  describe "DELETE #destroy" do
    it "deletes the user" do
      expect {
        delete :destroy
      }.to change(User, :count).by(-1)
    end

    it "redirects to root path" do
      delete :destroy
      expect(response).to redirect_to(root_path)
    end

    it "sets a success notice" do
      delete :destroy
      expect(flash[:notice]).to eq("Your account has been deleted.")
    end
  end
end

