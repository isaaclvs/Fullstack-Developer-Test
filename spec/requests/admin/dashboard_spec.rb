require 'rails_helper'

RSpec.describe "Admin::Dashboard", type: :request do
  let(:admin) { create(:user, role: :admin) }
  let(:user)  { create(:user) }

  describe "GET /admin/dashboard" do
    it "redirects non-admins with alert" do
      sign_in user
      get admin_dashboard_path
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("You are not authorized to perform this action.")
    end

    it "allows admins" do
      sign_in admin
      get admin_dashboard_path
      expect(response).to have_http_status(:ok)
    end
  end
end

