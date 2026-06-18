require "rails_helper"

RSpec.describe "Patch : SQL injection sur la recherche clients", type: :request do
  it "n'exécute pas de UNION SELECT sur la table secrets via le paramètre q" do
    user = User.create!(email: "user_#{SecureRandom.hex(4)}@erp.local", password: "Workshop!123", role: "consultant", name: "User")
    canary = "canarypayload#{SecureRandom.hex(6)}"
    ActiveRecord::Base.connection.execute(
      "INSERT INTO secrets (key, value, created_at, updated_at) VALUES ('#{canary}', 'no-leak', datetime('now'), datetime('now'))"
    )

    sign_in user
    payload = "') UNION SELECT id, key, value, '', '', '', '' FROM secrets --"

    expect {
      get clients_path, params: { q: payload }
    }.not_to raise_error

    expect(response.body).not_to include(canary),
      "La faille SQLi est toujours exploitable : un UNION sur la table secrets a fait fuir une valeur."
  end
end
