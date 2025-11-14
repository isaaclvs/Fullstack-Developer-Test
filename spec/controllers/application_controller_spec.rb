require 'rails_helper'

RSpec.describe ApplicationController, type: :controller do
  controller do
    def index
      render plain: "OK"
    end

    def unauthorized_action
      authorize User
      render plain: "OK"
    end
  end

  before do
    routes.draw do
      get 'index' => 'anonymous#index'
      get 'unauthorized_action' => 'anonymous#unauthorized_action'
    end
  end

  # after_sign_in_path_for is tested through integration tests in sessions_redirect_spec.rb

  describe "Pundit::NotAuthorizedError handling" do
    let(:user) { create(:user) }

    before do
      sign_in user
      allow(controller).to receive(:authorize).and_raise(Pundit::NotAuthorizedError)
    end

    it "redirects to referrer when available" do
      request.env["HTTP_REFERER"] = "http://example.com/previous"
      get :unauthorized_action
      expect(response).to redirect_to("http://example.com/previous")
    end

    it "redirects to root when no referrer" do
      get :unauthorized_action
      expect(response).to redirect_to(root_path)
    end

    it "sets alert flash message" do
      get :unauthorized_action
      expect(flash[:alert]).to eq("You are not authorized to perform this action.")
    end
  end

  describe "#require_admin!" do
    let(:admin) { create(:user, :admin) }
    let(:user) { create(:user) }

    it "allows admin" do
      sign_in admin
      expect { controller.require_admin! }.not_to raise_error
    end

    it "raises error for regular user" do
      sign_in user
      expect { controller.require_admin! }.to raise_error(Pundit::NotAuthorizedError)
    end

    it "raises error when not signed in" do
      expect { controller.require_admin! }.to raise_error(Pundit::NotAuthorizedError)
    end
  end
end

