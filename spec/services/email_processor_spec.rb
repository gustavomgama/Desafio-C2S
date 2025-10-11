require "rails_helper"

RSpec.describe EmailProcessor do
  let(:email_data) { File.read(Rails.root.join("spec/emails/email1.eml")) }
  let(:eml_file) { "email1.eml" }
  subject(:processor) { described_class.new(email_data, eml_file) }

  describe "#initialize" do
    it "parses email data into Mail object" do
      expect(processor.mail).to be_a(Mail::Message)
    end

    it "stores filename" do
      expect(processor.instance_variable_get(:@eml_file)).to eq(eml_file)
    end

    it "stores email data" do
      expect(processor.instance_variable_get(:@email_data)).to eq(email_data)
    end
  end

  describe "#select_parser" do
    context "with known sender loja@fornecedorA.com" do
      it "returns ProviderAParser" do
        expect(processor.select_parser).to eq(Parsers::ProviderAParser)
      end
    end

    context "with known sender contato@parceiroB.com" do
      let(:email_data) { File.read(Rails.root.join("spec/emails/email4.eml")) }

      it "returns PartnerBParser" do
        expect(processor.select_parser).to eq(Parsers::PartnerBParser)
      end
    end

    context "with unknown sender" do
      let(:email_data) { "From: unknown@foo.com\nSubject: Test\n\nBody" }

      it "returns nil" do
        expect(processor.select_parser).to be_nil
      end
    end

    context "when email has no From header" do
      let(:email_data) { "Subject: Test\n\nBody" }

      it "returns nil" do
        expect(processor.select_parser).to be_nil
      end
    end
  end

  describe "#process" do
    context "when processing succeeds" do
      it "creates a customer" do
        expect { processor.process }.to change { Customer.count }.by(1)
      end

      it "creates a success log" do
        expect { processor.process }.to change { ProcessLog.count }.by(1)

        log = ProcessLog.last

        expect(log.error).to be false
        expect(log.status).to eq("Arquivo processado com sucesso")
      end

      it "returns success hash" do
        result = processor.process

        expect(result[:success]).to be true
      end

      it "stores customer data correctly" do
        processor.process
        customer = Customer.last

        expect(customer.name).to eq("João da Silva")
        expect(customer.email).to eq("joao.silva@example.com")
        expect(customer.phone).to eq("(11) 91234-5678")
        expect(customer.product_id).to eq("ABC123")
      end

      it "includes customer_id in log" do
        processor.process

        log = ProcessLog.last
        customer = Customer.last

        expect(log.data["customer_id"]).to eq(customer.id)
      end
    end

    context "when parser not found" do
      let(:email_data) { "From: unknown@foo.com\nSubject: Test\n\nBody" }

      it "does not create customer" do
        expect { processor.process }.not_to change { Customer.count }
      end

      it "creates error log" do
        expect { processor.process }.to change { ProcessLog.count }.by(1)

        log = ProcessLog.last

        expect(log.error).to be true
        expect(log.status).to eq("Parser não encontrado para o remetente")
        expect(log.data).to eq({})
      end

      it "returns failure hash" do
        result = processor.process

        expect(result[:success]).to be false
      end
    end

    context "when no contact info found" do
      let(:email_data) { "From: loja@fornecedorA.com\nSubject: Test\n\nNo contact data." }

      it "does not create customer" do
        expect { processor.process }.not_to change { Customer.count }
      end

      it "creates error log with partial data" do
        expect { processor.process }.to change { ProcessLog.count }.by(1)

        log = ProcessLog.last

        expect(log.error).to be true
        expect(log.status).to eq("Sem informações de contato")
      end

      it "returns failure hash" do
        result = processor.process

        expect(result[:success]).to be false
      end
    end

    context "when exception occurs" do
      before do
        allow_any_instance_of(Parsers::ProviderAParser).to receive(:parse).and_raise(StandardError, "Test error")
      end

      it "does not create customer" do
        expect { processor.process }.not_to change { Customer.count }
      end

      it "creates error log" do
        expect { processor.process }.to change { ProcessLog.count }.by(1)

        log = ProcessLog.last

        expect(log.error).to be true
        expect(log.status).to match(/Falha no processamento: Test error/)
      end

      it "returns failure hash" do
        result = processor.process

        expect(result[:success]).to be false
      end

      it "does not raise exception" do
        expect { processor.process }.not_to raise_error
      end
    end

    context "integration: all 6 emails" do
      it "processes all successfully" do
        results = []

        (1..6).each do |i|
          data = File.read(Rails.root.join("spec/emails/email#{i}.eml"))
          proc = described_class.new(data, "email#{i}.eml")
          results << proc.process
        end

        expect(results.all? { |r| r[:success] }).to be true
        expect(Customer.count).to eq(6)
        expect(ProcessLog.where(error: false).count).to eq(6)
      end
    end
  end

  describe "#create_customer" do
    let(:data) do
      {
        name: "Test",
        email: "test@example.com",
        phone: "123",
        product_id: "TEST",
        subject: "Subject"
      }
    end

    it "creates customer with data" do
      expect { processor.send(:create_customer, data) }.to change { Customer.count }.by(1)
    end

    it "returns persisted customer" do
      customer = processor.send(:create_customer, data)

      expect(customer.first).to be_persisted
    end

    it "stores all attributes" do
      customer = processor.send(:create_customer, data)

      expect(customer.first.name).to eq("Test")
      expect(customer.first.email).to eq("test@example.com")
      expect(customer.first.phone).to eq("123")
    end
  end

  describe "#process_log" do
    let(:data) { { test: "value" } }

    it "creates log record" do
      expect {
        processor.send(:process_log, data: data, error: false, status: "OK")
      }.to change { ProcessLog.count }.by(1)
    end

    it "stores all attributes" do
      processor.send(:process_log, data: data, error: false, status: "OK")

      log = ProcessLog.last

      expect(log.eml_file.blob.filename.to_s).to eq(eml_file)
      expect(log.data).to eq({ "test" => "value" })
      expect(log.error).to be false
      expect(log.status).to eq("OK")
    end
  end
end
