module Parsers
  PARSER_REGISTRY = {}

  class BaseParser
    attr_reader :mail

    class << self
      def handles_sender(email)
        PARSER_REGISTRY[email] = self
      end

      def parser_for(sender)
        PARSER_REGISTRY[sender]
      end
    end

    def initialize(email_data)
      @email_data = email_data
      @mail = Mail.read_from_string(email_data)
    end

    def parse
      raise NotImplementedError, "#{self.class} deve implementar método #parse"
    end

    def contact_info?(data)
      data[:name].present? || data[:email].present? || data[:phone].present?
    end

    def body
      @body ||=
        if mail.multipart?
          (mail.text_part&.decoded || mail.body.decoded).to_s.force_encoding("UTF-8")
        else
          mail.body.decoded.to_s.force_encoding("UTF-8")
        end
    end
  end
end
