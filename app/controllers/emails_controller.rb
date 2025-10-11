class EmailsController < ApplicationController
  def new; end

  def create
    if params[:email_file].present?
      uploaded_file = params[:email_file]
      filename = uploaded_file.original_filename
      file_data = uploaded_file.read
      content_type = uploaded_file.content_type

      unless filename.downcase.end_with?(".eml") && content_type == "message/rfc822"
        flash[:alert] = "O arquivo deve ser um .eml válido."

        render :new, status: :unprocessable_content and return
      end

      EmailProcessingJob.perform_later(file_data, filename)

      redirect_to customers_path
    else
      flash[:alert] = "Selecione um arquivo .eml para upload."

      render :new, status: :unprocessable_content
    end
  end
end
