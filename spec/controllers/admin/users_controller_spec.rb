require "rails_helper"

RSpec.describe Admin::UsersController, type: :controller do
  let(:admin) { create(:user, :admin) }
  let(:user)  { create(:user) }

  before do
    sign_in admin
  end

  describe "GET #index" do
    it "returns http success" do
      get :index
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET #new" do
    it "returns http success" do
      get :new
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST #create" do
    context "with valid params" do
      let(:params) do
        {
          user: {
            full_name: "John Doe",
            email: "john@example.com",
            password: "password123",
            password_confirmation: "password123",
            role: "user"
          }
        }
      end

      it "creates a new user" do
        expect {
          post :create, params: params
        }.to change(User, :count).by(1)
      end

      it "redirects to index" do
        post :create, params: params
        expect(response).to redirect_to(admin_users_path)
      end
    end
  end

  describe "PATCH #update" do
    let(:params) do
      {
        id: user.id,
        user: { full_name: "Updated Name" }
      }
    end

    it "updates the user" do
      patch :update, params: params
      expect(user.reload.full_name).to eq("Updated Name")
    end

    it "redirects to index" do
      patch :update, params: params
      expect(response).to redirect_to(admin_users_path)
    end
  end

  describe "DELETE #destroy" do
    let!(:deletable_user) { create(:user) }

    it "removes the user" do
      expect {
        delete :destroy, params: { id: deletable_user.id }
      }.to change(User, :count).by(-1)
    end

    it "redirects to index" do
      delete :destroy, params: { id: deletable_user.id }
      expect(response).to redirect_to(admin_users_path)
    end
  end

  describe "PATCH #toggle_role" do
    let(:target_user) { create(:user) }

    it "toggles the user's role" do
      patch :toggle_role, params: { id: target_user.id }
      expect(target_user.reload.admin?).to be true
    end

    it "redirects to index" do
      patch :toggle_role, params: { id: target_user.id }
      expect(response).to redirect_to(admin_users_path)
    end
  end
end

