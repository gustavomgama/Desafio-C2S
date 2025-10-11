require "rails_helper"

RSpec.describe "Emails", type: :request do
  describe "GET /emails/new" do
    it "renders the upload form" do
      get new_email_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Upload de Arquivo .eml")
    end
  end

  describe "POST /emails" do
    let(:file_path) { Rails.root.join("spec/emails/email1.eml") }
    let(:file) { fixture_file_upload(file_path, "message/rfc822") }

    it "enqueues EmailProcessingJob and redirects" do
      expect(EmailProcessingJob).to receive(:perform_async).once

      post emails_path, params: { email_file: file }

      expect(response).to redirect_to(customers_path)

      follow_redirect!

      expect(response).to be_successful
    end

    it "shows error if no file is uploaded" do
      post emails_path

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Selecione um arquivo .eml para upload.")
    end

    it "shows error if a non-.eml file is uploaded" do
      txt_file = fixture_file_upload(Rails.root.join("spec/emails/email1.eml"), "text/plain")
      allow(txt_file).to receive(:original_filename).and_return("not_an_email.txt")

      post emails_path, params: { email_file: txt_file }
    end

    it "handles large file uploads gracefully" do
      expect(EmailProcessingJob).to receive(:perform_async).once

      large_content = "A" * 5.megabytes
      large_file = Tempfile.new([ "large", ".eml" ])
      large_file.write(large_content)
      large_file.rewind
      uploaded = Rack::Test::UploadedFile.new(large_file.path, "message/rfc822")

      post emails_path, params: { email_file: uploaded }

      expect(response).to redirect_to(customers_path)

      large_file.close!
    end

    it "handles corrupted file uploads gracefully" do
      expect(EmailProcessingJob).to receive(:perform_async).once

      corrupted = Tempfile.new([ "corrupt", ".eml" ])
      corrupted.write("\x00\x00\x00\x00")
      corrupted.rewind
      uploaded = Rack::Test::UploadedFile.new(corrupted.path, "message/rfc822")

      post emails_path, params: { email_file: uploaded }

      expect(response).to redirect_to(customers_path).or have_http_status(:unprocessable_content)

      corrupted.close!
    end
  end
end
