require "rails_helper"

RSpec.describe Parsers::PartnerBParser do
  describe "parser registration" do
    it "registers itself for contato@parceiroB.com" do
      expect(Parsers::BaseParser.parser_for("contato@parceiroB.com")).to eq(described_class)
    end
  end

  describe "#parse" do
    context "with email4.eml (complete data with 'Cliente:' pattern)" do
      let(:email_data) { File.read(Rails.root.join("spec/emails/email4.eml")) }
      subject(:parser) { described_class.new(email_data) }
      let(:result) { parser.parse }

      it "extracts all fields correctly" do
        expect(result).to include(
          name: "Ana Costa",
          email: "ana.costa@example.com",
          phone: "+55 31 97777-1111",
          product_id: "PROD-555",
          subject: "Cliente interessado no PROD-555"
        )
      end

      it "returns hash with all required keys" do
        expect(result.keys).to contain_exactly(:name, :email, :phone, :product_id, :subject)
      end

      it "passes contact_info validation" do
        expect(parser.contact_info?(result)).to be true
      end
    end

    context "with email5.eml (alternative labels: 'Nome completo:', 'E-mail de contato:')" do
      let(:email_data) { File.read(Rails.root.join("spec/emails/email5.eml")) }
      subject(:parser) { described_class.new(email_data) }
      let(:result) { parser.parse }

      it "extracts all fields" do
        expect(result).to include(
          name: "Ricardo Almeida",
          email: "ricardo.almeida@example.com",
          phone: "41 98888-2222",
          product_id: "PROD-888",
          subject: "Solicitação recebida - PROD-888"
        )
      end
    end

    context "with email6.eml (missing email)" do
      let(:email_data) { File.read(Rails.root.join("spec/emails/email6.eml")) }
      subject(:parser) { described_class.new(email_data) }
      let(:result) { parser.parse }

      it "extracts available fields" do
        expect(result[:name]).to eq("Fernanda Lima")
        expect(result[:phone]).to eq("61 93333-4444")
        expect(result[:product_id]).to eq("PROD-999")
      end

      it "returns nil for missing email" do
        expect(result[:email]).to be_nil
      end

      it "still passes validation (has name + phone)" do
        expect(parser.contact_info?(result)).to be true
      end
    end

    context "with minimal email (no contact data)" do
      let(:email_data) do
        "From: contato@parceiroB.com\nTo: vendas@suaempresa.com\nSubject: Teste\n\nMensagem."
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
        context "with 'Cliente:' pattern" do
          let(:email_data) { "From: contato@parceiroB.com\n\nCliente: Test" }

          it "extracts name" do
            expect(parser.send(:extract_name)).to eq("Test")
          end
        end

        context "with 'Nome completo:' pattern" do
          let(:email_data) { "From: contato@parceiroB.com\n\nNome completo: Full Name" }

          it "extracts name" do
            expect(parser.send(:extract_name)).to eq("Full Name")
          end
        end

        context "with 'Nome do cliente:' pattern" do
          let(:email_data) { "From: contato@parceiroB.com\n\nNome do cliente: Customer" }

          it "extracts name" do
            expect(parser.send(:extract_name)).to eq("Customer")
          end
        end
      end

      describe "#extract_product_id" do
        context "with 'Produto de interesse:' in body" do
          let(:email_data) { "From: contato@parceiroB.com\n\nProduto de interesse: PROD-111" }

          it "extracts product_id" do
            expect(parser.send(:extract_product_id)).to eq("PROD-111")
          end
        end

        context "with 'Código do produto:' in body" do
          let(:email_data) { "From: contato@parceiroB.com\n\nCódigo do produto: PROD-222" }

          it "extracts product_id" do
            expect(parser.send(:extract_product_id)).to eq("PROD-222")
          end
        end

        context "with PROD-XXX pattern in subject" do
          let(:email_data) { "From: contato@parceiroB.com\nSubject: PROD-333\n\nCorpo" }

          it "extracts product_id from subject" do
            expect(parser.send(:extract_product_id)).to eq("PROD-333")
          end
        end
      end
    end
  end
end
