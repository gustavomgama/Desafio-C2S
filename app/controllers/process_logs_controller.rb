class ProcessLogsController < ApplicationController
  def index
    @logs = ProcessLog.with_attached_eml_file.order(created_at: :desc)
  end
end
