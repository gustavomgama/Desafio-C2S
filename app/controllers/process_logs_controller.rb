
class ProcessLogsController < ApplicationController
  def index
    @logs = ProcessLog.with_attached_eml_file.order(created_at: :desc)
  end

  def reprocess
    log = ProcessLog.find(params[:id])
    if log.eml_file.attached?
      file_data = log.eml_file.download
      filename = log.eml_file.filename.to_s

      EmailProcessingJob.perform_async(file_data, filename, log.id)

      redirect_to process_logs_path, notice: "Reprocessamento iniciado para #{filename}."
    else
      redirect_to process_logs_path, alert: "Nenhum arquivo .eml anexado a este log."
    end
  end
end
