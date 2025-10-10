class EmailProcessor
  attr_reader :mail

  def initialize(email_data, eml_file, uploaded_file = nil)
    @email_data = email_data
    @eml_file = eml_file
    @uploaded_file = uploaded_file
    @mail = Mail.read_from_string(email_data)
  end

  def process
    parser_class = select_parser

    unless parser_class
      process_log(data: {}, error: true, status: "Parser not found for sender")
      return { success: false }
    end

    parser = parser_class.new(@email_data)
    data = parser.parse

    unless parser.contact_info?(data)
      process_log(data:, error: true, status: "No contact info found")
      return { success: false }
    end

    customer = create_customer(data)

    process_log(
      data: data.merge(customer_id: customer.id),
      error: false,
      status: "File has been processed successfully"
    )

    { success: true }

  rescue StandardError => e
    process_log(data: {}, error: true, status: "Processing failed: #{e.message}")

    { success: false }
  end

  def select_parser
    sender = mail.from&.first

    return nil unless sender

    Parsers::BaseParser.parser_for(sender)
  end

  def create_customer(data)
    Customer.create!(
      name: data[:name],
      email: data[:email],
      phone: data[:phone],
      product_id: data[:product_id],
      subject: data[:subject]
    )
  end

  def process_log(data:, error:, status:)
    log = ProcessLog.create!(
      data: data,
      error: error,
      status: status
    )

    if @uploaded_file && log.respond_to?(:eml_file)
      log.eml_file.attach(io: StringIO.new(@email_data), filename: @eml_file, content_type: "message/rfc822")
    end

    log
  end
end
