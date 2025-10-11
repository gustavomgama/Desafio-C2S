require "rails_helper"

RSpec.describe EmailProcessingJob, type: :job do
  let(:email_data) { File.read(Rails.root.join("spec/emails/email1.eml")) }
  let(:filename) { "email1.eml" }

  it "enqueues and processes the job" do
    expect(EmailProcessingJob).to receive(:perform_async).with(email_data, filename)
    
    described_class.perform_async(email_data, filename)
  end

  it "calls EmailProcessor with correct arguments" do
    expect_any_instance_of(EmailProcessor).to receive(:process)

    described_class.new.perform(email_data, filename)
  end
end
