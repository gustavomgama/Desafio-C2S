require "rails_helper"

RSpec.describe "ProcessLogs", type: :request do
  describe "GET /process_logs" do
    it "renders the logs index" do
      ProcessLog.create!(data: { foo: "bar" }, error: false, status: "ok")

      get process_logs_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Logs de Processamento")
      expect(response.body).to include("ok")
    end
      it "renders with no logs" do
        ProcessLog.delete_all

        get process_logs_path
        
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Logs de Processamento")
      end
  end
end
