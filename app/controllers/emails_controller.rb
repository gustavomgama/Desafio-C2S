class EmailsController < ApplicationController
  def new; end

  def create
    if params[:email_file].present?
      uploaded_file = params[:email_file]
      filename = uploaded_file.original_filename
      file_data = uploaded_file.read

      EmailProcessor.new(file_data, filename, uploaded_file).process

      flash[:notice] = "Arquivo enviado e processado com sucesso."
      redirect_to customers_path
    else
      flash[:alert] = "Selecione um arquivo .eml para upload."
      render :new, status: :unprocessable_entity
    end
  end
end
