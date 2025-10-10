require "rails_helper"

RSpec.describe Parsers::ProviderAParser do
  describe "parser registration" do
    it "registers itself for loja@fornecedorA.com" do
      expect(Parsers::BaseParser.parser_for("loja@fornecedorA.com")).to eq(described_class)
    end
  end

  describe "#parse" do
    context "with email1.eml (complete data)" do
      let(:email_data) { File.read(Rails.root.join("spec/emails/email1.eml")) }
      subject(:parser) { described_class.new(email_data) }
      let(:result) { parser.parse }

      it "extracts all fields correctly" do
        expect(result).to include(
          name: "João da Silva",
          email: "joao.silva@example.com",
          phone: "(11) 91234-5678",
          product_id: "ABC123",
          subject: "Pedido de orçamento - Produto ABC123"
        )
      end

      it "returns hash with all required keys" do
        expect(result.keys).to contain_exactly(:name, :email, :phone, :product_id, :subject)
      end

      it "passes contact_info validation" do
        expect(parser.contact_info?(result)).to be true
      end
    end

    context "with email2.eml (alternative format with 'Nome:')" do
      let(:email_data) { File.read(Rails.root.join("spec/emails/email2.eml")) }
      subject(:parser) { described_class.new(email_data) }
      let(:result) { parser.parse }

      it "extracts all fields" do
        expect(result).to include(
          name: "Maria Oliveira",
          email: "maria.oliveira@example.com",
          phone: "21 99876-5432",
          product_id: "XYZ987",
          subject: "Interesse no produto XYZ987"
        )
      end
    end

    context "with email3.eml (missing phone)" do
      let(:email_data) { File.read(Rails.root.join("spec/emails/email3.eml")) }
      subject(:parser) { described_class.new(email_data) }
      let(:result) { parser.parse }

      it "extracts available fields" do
        expect(result[:name]).to eq("Pedro Santos")
        expect(result[:email]).to eq("pedro.santos@example.com")
        expect(result[:product_id]).to eq("LMN456")
      end

      it "returns nil for missing phone" do
        expect(result[:phone]).to be_nil
      end

      it "still passes validation (has name + email)" do
        expect(parser.contact_info?(result)).to be true
      end
    end

    context "with minimal email (no contact data)" do
      let(:email_data) do
        "From: loja@fornecedorA.com\nTo: vendas@suaempresa.com\nSubject: Teste\n\nMensagem sem dados."
      end
      
      subject(:parser) { described_class.new(email_data) }
      let(:result) { parser.parse }

      it "returns nil for all contact fields" do
        expect(result[:name]).to be_nil
        expect(result[:email]).to be_nil
        expect(result[:phone]).to be_nil
        expect(result[:product_id]).to be_nil
      end

      it "extracts subject" do
        expect(result[:subject]).to eq("Teste")
      end

      it "fails validation" do
        expect(parser.contact_info?(result)).to be false
      end
    end

    describe "field extraction patterns" do
      subject(:parser) { described_class.new(email_data) }

      describe "#extract_name" do
        context "with 'Nome do cliente:' pattern" do
          let(:email_data) { "From: loja@fornecedorA.com\n\nNome do cliente: Test Name" }

          it "extracts name" do
            expect(parser.send(:extract_name)).to eq("Test Name")
          end
        end

        context "with 'Nome:' pattern" do
          let(:email_data) { "From: loja@fornecedorA.com\n\nNome: Another Name" }

          it "extracts name" do
            expect(parser.send(:extract_name)).to eq("Another Name")
          end
        end

        context "with 'Cliente:' pattern" do
          let(:email_data) { "From: loja@fornecedorA.com\n\nCliente: Client Name" }

          it "extracts name" do
            expect(parser.send(:extract_name)).to eq("Client Name")
          end
        end
      end

      describe "#extract_product_id" do
        context "with 'código' keyword in body" do
          let(:email_data) { "From: loja@fornecedorA.com\n\nInteresse no código ABC999" }

          it "extracts product_id" do
            expect(parser.send(:extract_product_id)).to eq("ABC999")
          end
        end

        context "with 'produto' keyword in body" do
          let(:email_data) { "From: loja@fornecedorA.com\n\nInteresse no produto XYZ888" }

          it "extracts product_id" do
            expect(parser.send(:extract_product_id)).to eq("XYZ888")
          end
        end

        context "with ABC123 pattern in subject" do
          let(:email_data) { "From: loja@fornecedorA.com\nSubject: DEF456\n\nCorpo" }

          it "extracts product_id from subject" do
            expect(parser.send(:extract_product_id)).to eq("DEF456")
          end
        end

        context "with PROD-XXX pattern in subject" do
          let(:email_data) { "From: loja@fornecedorA.com\nSubject: PROD-777\n\nCorpo" }

          it "extracts product_id from subject" do
            expect(parser.send(:extract_product_id)).to eq("PROD-777")
          end
        end
      end
    end
  end
end
