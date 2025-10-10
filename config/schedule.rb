every 1.day, at: "12:00 pm" do
  runner "LogCleanupJob.perform_later"
end
