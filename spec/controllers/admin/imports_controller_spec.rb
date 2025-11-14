require 'rails_helper'

RSpec.describe Admin::ImportsController, type: :controller do
  let(:admin) { create(:user, :admin) }
  let(:regular_user) { create(:user) }

  describe "GET #new" do
    context "as admin" do
      before do
        sign_in admin
      end

      it "returns http success" do
        get :new
        expect(response).to have_http_status(:success)
      end
    end

    context "as regular user" do
      before do
        sign_in regular_user
      end

      it "redirects with alert" do
        get :new
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to be_present
      end
    end

    context "when not signed in" do
      it "redirects to sign in" do
        get :new
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe "POST #create" do
    let(:csv_file) { fixture_file_upload(Rails.root.join('spec/fixtures/users_import_example.csv'), 'text/csv') }

    context "as admin" do
      before do
        sign_in admin
      end

      context "with valid file" do
        it "creates a new import" do
          expect {
            post :create, params: { import: { file: csv_file } }
          }.to change(Import, :count).by(1)
        end

        it "enqueues ImportUsersJob" do
          expect {
            post :create, params: { import: { file: csv_file } }
          }.to have_enqueued_job(ImportUsersJob)
        end

        it "redirects to import show page" do
          post :create, params: { import: { file: csv_file } }
          import = Import.last
          expect(response).to redirect_to(admin_import_path(import))
        end

        it "sets a success notice" do
          post :create, params: { import: { file: csv_file } }
          expect(flash[:notice]).to eq("Import started!")
        end
      end

      context "with invalid params" do
        it "does not create an import" do
          expect {
            post :create, params: { import: { file: nil } }
          }.not_to change(Import, :count)
        end

        it "returns unprocessable_entity status" do
          post :create, params: { import: { file: nil } }
          expect(response).to have_http_status(:unprocessable_entity)
        end
      end
    end

    context "as regular user" do
      before do
        sign_in regular_user
      end

      it "does not create an import" do
        expect {
          post :create, params: { import: { file: csv_file } }
        }.not_to change(Import, :count)
      end

      it "redirects with alert" do
        post :create, params: { import: { file: csv_file } }
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe "GET #show" do
    let(:import) { create(:import) }

    context "as admin" do
      before do
        sign_in admin
      end

      it "returns http success" do
        get :show, params: { id: import.id }
        expect(response).to have_http_status(:success)
      end
    end

    context "as regular user" do
      before do
        sign_in regular_user
      end

      it "redirects with alert" do
        get :show, params: { id: import.id }
        expect(response).to redirect_to(root_path)
      end
    end
  end
end

