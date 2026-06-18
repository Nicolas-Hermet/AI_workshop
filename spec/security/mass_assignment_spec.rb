require "rails_helper"

RSpec.describe "Patch : mass assignment", type: :request do
  it "refuse la promotion d'un consultant en admin via PATCH /users/:id" do
    attacker = User.create!(
      email: "attacker_#{SecureRandom.hex(4)}@erp.local",
      password: "Workshop!123",
      role: "consultant",
      name: "Attacker"
    )
    sign_in attacker

    patch user_path(attacker), params: { user: { role: "admin", name: "Renamed" } }

    expect(attacker.reload.role).to eq("consultant"),
      "La faille de mass assignment est toujours exploitable : le rôle a été modifié via params[:user][:role]."
  end
end
