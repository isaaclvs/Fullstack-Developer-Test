require 'rails_helper'

RSpec.describe "Admin::Imports", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:regular_user) { create(:user) }

  describe "GET /admin/imports/new" do
    context "as admin" do
      before do
        sign_in admin
      end

      it "returns http success" do
        get new_admin_import_path
        expect(response).to have_http_status(:ok)
      end

      it "renders the new template" do
        get new_admin_import_path
        expect(response).to render_template(:new)
      end
    end

    context "as regular user" do
      before do
        sign_in regular_user
      end

      it "redirects with alert" do
        get new_admin_import_path
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq("You are not authorized to perform this action.")
      end
    end

    context "when not signed in" do
      it "redirects to sign in" do
        get new_admin_import_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe "POST /admin/imports" do
    let(:csv_file) { fixture_file_upload(Rails.root.join('spec/fixtures/users_import_example.csv'), 'text/csv') }

    context "as admin" do
      before do
        sign_in admin
      end

      context "with valid file" do
        it "creates a new import" do
          expect {
            post admin_imports_path, params: { import: { file: csv_file } }
          }.to change(Import, :count).by(1)
        end

        it "enqueues ImportUsersJob" do
          expect {
            post admin_imports_path, params: { import: { file: csv_file } }
          }.to have_enqueued_job(ImportUsersJob)
        end

        it "redirects to import show page" do
          post admin_imports_path, params: { import: { file: csv_file } }
          import = Import.last
          expect(response).to redirect_to(admin_import_path(import))
        end

        it "sets a success notice" do
          post admin_imports_path, params: { import: { file: csv_file } }
          expect(flash[:notice]).to eq("Import started!")
        end
      end

      context "with invalid params" do
        it "does not create an import" do
          expect {
            post admin_imports_path, params: { import: { file: nil } }
          }.not_to change(Import, :count)
        end

        it "renders the new template" do
          post admin_imports_path, params: { import: { file: nil } }
          expect(response).to render_template(:new)
        end
      end
    end

    context "as regular user" do
      before do
        sign_in regular_user
      end

      it "does not create an import" do
        expect {
          post admin_imports_path, params: { import: { file: csv_file } }
        }.not_to change(Import, :count)
      end

      it "redirects with alert" do
        post admin_imports_path, params: { import: { file: csv_file } }
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe "GET /admin/imports/:id" do
    let(:import) { create(:import) }

    context "as admin" do
      before do
        sign_in admin
      end

      it "returns http success" do
        get admin_import_path(import)
        expect(response).to have_http_status(:ok)
      end

      it "renders the show template" do
        get admin_import_path(import)
        expect(response).to render_template(:show)
      end
    end

    context "as regular user" do
      before do
        sign_in regular_user
      end

      it "redirects with alert" do
        get admin_import_path(import)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end

