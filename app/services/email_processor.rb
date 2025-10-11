class EmailProcessor
  attr_reader :mail

  def initialize(email_data, eml_file, uploaded_file = nil, reprocess_log_id = nil)
    @email_data = email_data
    @eml_file = eml_file
    @uploaded_file = uploaded_file
    @reprocess_log_id = reprocess_log_id
    @mail = Mail.read_from_string(email_data)
  end

  def process
    parser_class = select_parser

    unless parser_class
      status_msg = @reprocess_log_id ? "Reprocessamento: Parser não encontrado para o remetente" : "Parser não encontrado para o remetente"
      process_log(data: {}, error: true, status: status_msg)
      return { success: false }
    end

    parser = parser_class.new(@email_data)
    data = parser.parse

    unless parser.contact_info?(data)
      status_msg = @reprocess_log_id ? "Reprocessamento: Sem informações de contato" : "Sem informações de contato"
      process_log(data:, error: true, status: status_msg)
      return { success: false }
    end

    customer, was_created = create_customer(data)

    if @reprocess_log_id
      if was_created
        status_msg = "Reprocessamento: novo cliente criado"
      else
        status_msg = "Reprocessamento: cliente existente (sem duplicação)"
      end
    else
      status_msg = "Arquivo processado com sucesso"
    end

    process_log(
      data: data.merge(customer_id: customer.id),
      error: false,
      status: status_msg
    )

    { success: true }

  rescue StandardError => e
    status_msg = @reprocess_log_id ? "Reprocessamento: #{e.message}" : "Falha no processamento: #{e.message}"
    process_log(data: {}, error: true, status: status_msg)

    { success: false }
  end

  def select_parser
    sender = mail.from&.first

    return nil unless sender

    Parsers::BaseParser.parser_for(sender)
  end

  def create_customer(data)
    customer = Customer.find_by(email: data[:email])

    if customer
      [ customer, false ]
    else
      new_customer = Customer.create!(
        name: data[:name],
        email: data[:email],
        phone: data[:phone],
        product_id: data[:product_id],
        subject: data[:subject]
      )
      [ new_customer, true ]
    end
  end

  def process_log(data:, error:, status:)
    log = ProcessLog.create!(
      data: data,
      error: error,
      status: status
    )

    if @reprocess_log_id
      original_log = ProcessLog.find(@reprocess_log_id)
      if original_log.eml_file.attached?
        log.eml_file.attach(
          io: StringIO.new(original_log.eml_file.download),
          filename: original_log.eml_file.filename.to_s,
          content_type: "message/rfc822"
        )
      end
    else
      log.eml_file.attach(io: StringIO.new(@email_data), filename: @eml_file, content_type: "message/rfc822")
    end

    log
  end
end
