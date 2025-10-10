require "rails_helper"

RSpec.describe LogCleanupJob, type: :job do
  it "removes logs older than 7 days" do
    old_log = ProcessLog.create!(data: {}, error: false, status: "old", created_at: 8.days.ago)
    new_log = ProcessLog.create!(data: {}, error: false, status: "new", created_at: 1.day.ago)

    expect {
      described_class.perform_now
    }.to change { ProcessLog.count }.by(-1)

    expect(ProcessLog.exists?(old_log.id)).to be false

    expect(ProcessLog.exists?(new_log.id)).to be true
  end

  it "does nothing if there are no old logs" do
    ProcessLog.create!(data: {}, error: false, status: "recent", created_at: 1.day.ago)

    expect { described_class.perform_now }.not_to change { ProcessLog.count }
  end
end
