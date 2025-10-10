require "rails_helper"

RSpec.describe "Customers", type: :request do
  describe "GET /customers" do
    it "renders the customers index" do
      Customer.create!(name: "Test", email: "test@example.com", phone: "123", product_id: "X", subject: "S")
      
      get customers_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Customers Criados")
      expect(response.body).to include("Test")
    end
      it "renders with no customers" do
        Customer.delete_all

        get customers_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Customers Criados")
      end
  end
end
