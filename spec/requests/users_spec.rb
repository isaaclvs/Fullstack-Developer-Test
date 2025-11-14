require 'rails_helper'

RSpec.describe "Users (Profile)", type: :request do
  let(:user) { create(:user) }

  before do
    sign_in user
  end

  describe "GET /profile" do
    it "returns http success" do
      get profile_path
      expect(response).to have_http_status(:ok)
    end

    it "renders the show template" do
      get profile_path
      expect(response).to render_template(:show)
    end

    it "blocks access when not signed in" do
      sign_out user
      get profile_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "GET /profile/edit" do
    it "returns http success" do
      get edit_profile_path
      expect(response).to have_http_status(:ok)
    end

    it "renders the edit template" do
      get edit_profile_path
      expect(response).to render_template(:edit)
    end
  end

  describe "PATCH /profile" do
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
        patch profile_path, params: valid_params
        expect(user.reload.full_name).to eq("Updated Name")
      end

      it "redirects to profile" do
        patch profile_path, params: valid_params
        expect(response).to redirect_to(profile_path)
      end

      it "sets a success notice" do
        patch profile_path, params: valid_params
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
        patch profile_path, params: invalid_params
        expect(user.reload.full_name).to eq(original_name)
      end

      it "renders the edit template" do
        patch profile_path, params: invalid_params
        expect(response).to render_template(:edit)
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
        patch profile_path, params: avatar_params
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
        patch profile_path, params: avatar_url_params
        expect(user.reload.avatar_image).to eq("https://example.com/avatar.jpg")
      end
    end
  end

  describe "DELETE /profile" do
    it "deletes the user account" do
      expect {
        delete profile_path
      }.to change(User, :count).by(-1)
    end

    it "redirects to root path" do
      delete profile_path
      expect(response).to redirect_to(root_path)
    end

    it "sets a success notice" do
      delete profile_path
      expect(flash[:notice]).to eq("Your account has been deleted.")
    end
  end
end

