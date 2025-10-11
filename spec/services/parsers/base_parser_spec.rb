require "rails_helper"

RSpec.describe Parsers::BaseParser do
  describe "class methods" do
    describe "#handles_sender and #parser_for" do
      it "allows parsers to self-register" do
        test_parser = Class.new(described_class)
        stub_const("TestParser", test_parser)

        TestParser.handles_sender("test@example.com")

        expect(described_class.parser_for("test@example.com")).to eq(TestParser)
      end

      it "returns nil for unknown sender" do
        expect(described_class.parser_for("unknown@example.com")).to be_nil
      end
    end
  end

  describe "instance methods" do
    let(:email_data) { "From: test@example.com\nTo: test@dest.com\nSubject: Test\n\nBody content" }
    subject(:parser) { described_class.new(email_data) }

    describe "#initialize" do
      it "parses email data into Mail object" do
        expect(parser.mail).to be_a(Mail::Message)
      end

      it "correctly parses email headers" do
        expect(parser.mail.from).to eq([ "test@example.com" ])
        expect(parser.mail.to).to eq([ "test@dest.com" ])
        expect(parser.mail.subject).to eq("Test")
      end

      it "stores email data" do
        expect(parser.instance_variable_get(:@email_data)).to eq(email_data)
      end
    end

    describe "#parse" do
      it "raises NotImplementedError" do
        expect { parser.parse }.to raise_error(
          NotImplementedError,
          /deve implementar método #parse/
        )
      end

      it "includes class name in error message" do
        expect { parser.parse }.to raise_error(
          NotImplementedError,
          /Parsers::BaseParser/
        )
      end
    end

    describe "#contact_info?" do
      context "when has name" do
        it "returns true" do
          expect(parser.contact_info?({ name: "John", email: nil, phone: nil })).to be true
        end
      end

      context "when has email" do
        it "returns true" do
          expect(parser.contact_info?({ name: nil, email: "test@example.com", phone: nil })).to be true
        end
      end

      context "when has phone" do
        it "returns true" do
          expect(parser.contact_info?({ name: nil, email: nil, phone: "123456" })).to be true
        end
      end

      context "when has multiple contact fields" do
        it "returns true" do
          expect(parser.contact_info?({ name: "John", email: "test@example.com", phone: "123" })).to be true
        end
      end

      context "when all fields are nil" do
        it "returns false" do
          expect(parser.contact_info?({ name: nil, email: nil, phone: nil })).to be false
        end
      end

      context "when all fields are empty strings" do
        it "returns false" do
          expect(parser.contact_info?({ name: "", email: "", phone: "" })).to be false
        end
      end

      context "when all fields are whitespace" do
        it "returns false" do
          expect(parser.contact_info?({ name: "  ", email: "  ", phone: "  " })).to be false
        end
      end
    end

    describe "#body" do
      context "with simple email" do
        it "returns decoded body" do
          expect(parser.body).to eq("Body content")
        end

        it "returns a String" do
          expect(parser.body).to be_a(String)
        end
      end

      context "with multipart email (text + HTML)" do
        let(:email_data) do
          Mail.new do
            from "sender@example.com"
            to "receiver@example.com"
            subject "Multipart"
            text_part { body "Text content" }
            html_part { body "<b>HTML content</b>" }
          end.to_s
        end

        it "returns text part" do
          expect(parser.body).to include("Text content")
        end

        it "does not return HTML part" do
          expect(parser.body).not_to include("<b>HTML content</b>")
        end
      end

      context "with multipart email (HTML only)" do
        let(:email_data) do
          Mail.new do
            from "sender@example.com"
            to "receiver@example.com"
            subject "HTML Only"
            html_part { body "<b>HTML only</b>" }
          end.to_s
        end

        it "falls back to body" do
          expect(parser.body).to include("HTML only")
        end
      end

      context "memoization" do
        it "caches result on first call" do
          first = parser.body
          second = parser.body

          expect(first.object_id).to eq(second.object_id)
        end
      end
    end
  end
end
