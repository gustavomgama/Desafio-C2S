class LogCleanupJob < ApplicationJob
  queue_as :default

  def perform
    ProcessLog.where("created_at < ?", 7.days.ago).find_each(&:destroy)
  end
end
