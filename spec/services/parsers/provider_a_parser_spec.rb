require "rails_helper"

RSpec.describe Parsers::ProviderAParser do
  let(:eml_path) { Rails.root.join("spec/emails/email1.eml") }
  let(:email_data) { File.read(eml_path) }
  subject(:parser) { described_class.new(email_data) }

  describe "#parse" do
    it "extracts all fields from a typical FornecedorA email" do
      data = parser.parse

      expect(data[:name]).to eq("João da Silva")
      expect(data[:email]).to eq("joao.silva@example.com")
      expect(data[:phone]).to eq("(11) 91234-5678")
      expect(data[:product_id]).to eq("ABC123")
      expect(data[:subject]).to eq("Pedido de orçamento - Produto ABC123")
    end

    it "extracts fields when some are missing" do
      email_data = File.read(Rails.root.join("spec/emails/email3.eml"))

      parser = described_class.new(email_data)

      data = parser.parse

      expect(data[:name]).to eq("Pedro Santos")
      expect(data[:email]).to eq("pedro.santos@example.com")
      expect(data[:phone]).to be_nil
      expect(data[:product_id]).to eq("LMN456")
      expect(data[:subject]).to eq("Solicitação de cotação - Produto LMN456")
    end

    it "extracts fields with alternative field labels and formats" do
      email_data = File.read(Rails.root.join("spec/emails/email2.eml"))

      parser = described_class.new(email_data)

      data = parser.parse

      expect(data[:name]).to eq("Maria Oliveira")
      expect(data[:email]).to eq("maria.oliveira@example.com")
      expect(data[:phone]).to eq("21 99876-5432")
      expect(data[:product_id]).to eq("XYZ987")
      expect(data[:subject]).to eq("Interesse no produto XYZ987")
    end

    it "returns nil for fields not present in the email" do
      email_data = "From: loja@fornecedorA.com\nTo: vendas@suaempresa.com\nSubject: Teste\n\nMensagem sem dados de contato."

      parser = described_class.new(email_data)

      data = parser.parse

      expect(data[:name]).to be_nil
      expect(data[:email]).to be_nil
      expect(data[:phone]).to be_nil
      expect(data[:product_id]).to be_nil
      expect(data[:subject]).to eq("Teste")
    end
  end
end
