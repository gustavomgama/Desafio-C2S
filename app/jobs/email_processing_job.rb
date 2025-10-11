class EmailProcessingJob
  include Sidekiq::Job

  def perform(email_data, filename, reprocess_log_id = nil)
    EmailProcessor.new(email_data, filename, nil, reprocess_log_id).process
  end
end
