require "rails_helper"

RSpec.describe "Patch : IDOR sur missions", type: :request do
  it "empêche un consultant d'accéder à la mission d'un autre consultant via GET /missions/:id" do
    client = Client.create!(name: "Victim Co")
    owner = User.create!(email: "owner_#{SecureRandom.hex(4)}@erp.local", password: "Workshop!123", role: "consultant", name: "Owner")
    attacker = User.create!(email: "attacker_#{SecureRandom.hex(4)}@erp.local", password: "Workshop!123", role: "consultant", name: "Attacker")
    mission = Mission.create!(title: "Secret", client: client, consultant: owner, hours: 10, hourly_rate: 100, private_notes: "secret-payload")

    sign_in attacker
    get mission_path(mission)

    expect(response.body).not_to include("secret-payload"),
      "La faille IDOR est toujours exploitable : un consultant peut lire les notes privées d'une mission qu'il ne possède pas."
    expect(response.status).to satisfy("être 302 (redirect) ou 403/404") { |code| [302, 403, 404].include?(code) }
  end
end
