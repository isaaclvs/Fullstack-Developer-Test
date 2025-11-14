require 'rails_helper'

RSpec.describe "User login redirects", type: :request do
  let(:admin) { create(:user, role: :admin) }
  let(:user)  { create(:user) }

  describe "after sign in" do
    it "redirects admin to dashboard" do
      post user_session_path, params: { user: { email: admin.email, password: admin.password } }
      expect(response).to redirect_to(admin_dashboard_path)
    end

    it "redirects normal user to profile" do
      post user_session_path, params: { user: { email: user.email, password: user.password } }
      expect(response).to redirect_to(profile_path)
    end
  end
end

