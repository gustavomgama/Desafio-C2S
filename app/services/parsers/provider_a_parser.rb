module Parsers
  class ProviderAParser < BaseParser
    handles_sender "loja@fornecedorA.com"

    def parse
      {
        name: extract_name,
        email: extract_email,
        phone: extract_phone,
        product_id: extract_product_id,
        subject: mail.subject
      }
    end

    def extract_name
      patterns = [
        /Nome(?:\s+do\s+cliente)?\s*:\s*(.+?)(?:\n|$)/i,
        /Cliente\s*:\s*(.+?)(?:\n|$)/i
      ]

      patterns.each do |pat|
        name = body.match(pat)
        return name[1].strip if name && name[1]&.strip&.length > 0
      end

      nil
    end

    def extract_email
      patterns = [
        /E-?mail(?:\s+de\s+contato)?\s*:\s*([^\s\n]+)/i,
        /Email\s*:\s*([^\s\n]+)/i
      ]

      patterns.each do |pat|
        email = body.match(pat)
        return email[1].strip if email && email[1]&.strip&.length > 0
      end

      nil
    end

    def extract_phone
      patterns = [
        /Telefone\s*:\s*(.+?)(?:\n|$)/i
      ]

      patterns.each do |pat|
        phone = body.match(pat)
        return phone[1].strip if phone && phone[1]&.strip&.length > 0
      end

      nil
    end

    def extract_product_id
      patterns = [
        /Produto(?:\s+de\s+interesse)?\s*:\s*([A-Z0-9\-]+)/i,
        /Código(?:\s+do\s+produto)?\s*:\s*([A-Z0-9\-]+)/i,
        /Produto\s*:\s*([A-Z0-9\-]+)/i,
        /código\s+([A-Z0-9]+)/i,
        /produto\s+([A-Z0-9]+)/i
      ]

      patterns.each do |pat|
        product_id = body.match(pat)
        return product_id[1].strip if product_id && product_id[1]&.strip&.length > 0
      end

      subj_patterns = [
        /Produto(?:\s+de\s+interesse)?\s*:\s*([A-Z0-9\-]+)/i,
        /Código(?:\s+do\s+produto)?\s*:\s*([A-Z0-9\-]+)/i,
        /código\s+([A-Z0-9]+)/i,
        /produto\s+([A-Z0-9]+)/i,
        /\b([A-Z]{3}\d{3})\b/,
        /\b(PROD-\d+)\b/i
      ]

      subj_patterns.each do |pat|
        product_id = mail.subject&.match(pat)
        return product_id[1].strip if product_id && product_id[1]&.strip&.length > 0
      end

      nil
    end
  end
end
