class EmailProcessingJob < ApplicationJob
  queue_as :default

  def perform(email_data, filename)
    EmailProcessor.new(email_data, filename).process
  end
end
