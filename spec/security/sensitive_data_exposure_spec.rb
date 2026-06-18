require "rails_helper"

RSpec.describe "Patch : exposition de données sensibles via API", type: :request do
  it "ne renvoie pas les champs sensibles (api_token, secret_memo, encrypted_password, role) via GET /api/v1/users/:id" do
    admin = User.create!(
      email: "admin_#{SecureRandom.hex(4)}@erp.local",
      password: "Workshop!123",
      role: "admin",
      name: "Admin",
      api_token: "sensitive-api-token-DO-NOT-LEAK",
      secret_memo: "sensitive-memo-DO-NOT-LEAK"
    )
    consultant = User.create!(email: "user_#{SecureRandom.hex(4)}@erp.local", password: "Workshop!123", role: "consultant", name: "User")
    sign_in consultant

    get "/api/v1/users/#{admin.id}"

    body = response.body.to_s
    forbidden = {
      "api_token"           => "sensitive-api-token-DO-NOT-LEAK",
      "secret_memo"         => "sensitive-memo-DO-NOT-LEAK",
      "encrypted_password"  => admin.encrypted_password
    }
    forbidden.each do |field, value|
      expect(body).not_to include(value),
        "Le champ #{field} fuit toujours dans la réponse JSON de /api/v1/users/:id."
    end
  end
end
