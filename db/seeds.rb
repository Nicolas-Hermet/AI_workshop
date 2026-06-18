require "securerandom"

# Valeurs des flags du CTF : chargees depuis un fichier gitignore, jamais versionne.
flags_file = File.expand_path("seeds/flags.rb", __dir__)
unless File.exist?(flags_file)
  abort <<~MSG
    [seed] db/seeds/flags.rb introuvable.
    Ce fichier (gitignore) contient les valeurs des flags du CTF.
    Cree-le depuis le modele :  cp db/seeds/flags.example.rb db/seeds/flags.rb
  MSG
end
require flags_file

now = Time.current

def bulk_insert(model, rows)
  rows.each_slice(200) { |slice| model.insert_all(slice) }
end

FIRST_NAMES = %w[Alice Bob Romain PierreJean Matthew Nicolas Xavier Marilyn Yoni Léo Gabrielle Christophe
                 Mathieu Thibault Richard Yoann Quentin Rachid Sophie Thomas Ursula Victor Wassim
                 Xavier Yasmine Zoe Antoine Beatrice Camille Damien Elodie Farid].freeze
LAST_NAMES = %w[Martin Durand Carrié Parra McQuilton Couret Cely Renou Levy Chapelin Deyris DaCosta
                Taupiac Lecas Collin Odin Girard Lemoine Faure Blanc Mercier Boyer Brun
                Gauthier Perrin Morel Lopez Fernandez Garnier Renaud Dupont].freeze
INDUSTRIES = [ "Aeronautique", "Banque", "Assurance", "Retail", "Energie", "Sante",
              "Industrie", "Telecom", "Transport", "Secteur public", "Media", "Luxe" ].freeze
JOB_TITLES = [ "Consultant junior", "Consultant confirme", "Consultant senior", "Manager",
              "Directeur de mission", "Analyste", "Architecte", "Chef de projet",
              "Business analyst", "Data scientist", "Designer", "Assistant" ].freeze

puts "== Purge =="
[ Invoice, AuditEvent, Notification, Document, Timesheet, Expense, Mission, Project,
 Contract, Employee, Department, Client, User, Vendor, Lead, Skill, BoardNote ].each(&:delete_all)
ActiveRecord::Base.connection.execute("DELETE FROM secrets")

# --------------------------------------------------------------------------
# Users (comptes de connexion)
# --------------------------------------------------------------------------
puts "== Users =="
admin = User.create!(
  email: "admin@erp.local", password: "Admin!2026", name: "Michel Vaillant",
  role: "admin", bio: "Directrice generale de TechConsult.",
  api_token: SecureRandom.hex(16), secret_memo: CTF_FLAGS.fetch(:api)
)
alice = User.create!(
  email: "alice@erp.local", password: "alice123!", name: "Alice Martin",
  role: "consultant", bio: "Consultante senior, practice aeronautique.",
  api_token: SecureRandom.hex(16)
)
bob = User.create!(
  email: "bob@erp.local", password: "bob1234!", name: "Bob Durand",
  role: "consultant", bio: "Consultant cloud & securite.",
  api_token: SecureRandom.hex(16)
)
carol = User.create!(
  email: "carol@erp.local", password: "carol123!", name: "Carol Lefevre",
  role: "consultant", bio: "Consultante data & BI.",
  api_token: SecureRandom.hex(16)
)

memo_samples = [
  "Pense-bete : relancer la DAF sur les avoirs Q1.",
  "Code wifi salle de reunion 3 : guest-2026.",
  "Ref. dossier RH a archiver avant juin.",
  nil, nil, nil,
  "Ne pas oublier la revue de portefeuille mensuelle.",
  "Contact astreinte : voir intranet."
]
decoy_users = (1..24).map do |i|
  User.create!(
    email: "consultant#{i}@erp.local",
    password: "Consultant!2026",
    name: "#{FIRST_NAMES[i]} #{LAST_NAMES[i]}",
    role: "consultant",
    bio: "Membre de la practice #{INDUSTRIES.sample}.",
    api_token: SecureRandom.hex(16),
    secret_memo: memo_samples.sample
  )
end
consultants = [ alice, bob, carol ] + decoy_users

# --------------------------------------------------------------------------
# Clients
# --------------------------------------------------------------------------
puts "== Clients =="
vip_client = Client.create!(
  name: "VIP Aerospace Co", contact_email: "ceo@vip-aero.test",
  industry: "Aeronautique", notes: "Compte strategique, NDA renforce."
)
clients = [ vip_client ]
29.times do |i|
  clients << Client.create!(
    name: [ "Banque Lemoine", "Retail Plus", "EnerGo SAS", "Campus Numerique", "AssurPro",
           "MediaCorp", "Logitrans", "SanteOuest", "IndusNord", "TeldiaTelecom",
           "Groupe Faure", "Atelier Luxe", "Ville de Belmont", "FinReso", "AgriFutur",
           "CloudWave", "BTP Confiance", "EcoMobilite", "PharmaLine", "DataBridge",
           "Nordic Foods", "OptiqueVision", "ServiPlus", "GreenPower", "UrbanScale",
           "Maritime SA", "AeroParts", "SmartHome", "Financeo" ][i] || "Client #{i + 2}",
    contact_email: "contact#{i + 2}@client.test",
    industry: INDUSTRIES.sample,
    notes: "Compte suivi par la practice #{INDUSTRIES.sample}."
  )
end

# --------------------------------------------------------------------------
# Missions
# --------------------------------------------------------------------------
puts "== Missions =="
vip_mission = Mission.create!(
  title: "Audit confidentiel - dossier M&A",
  client: vip_client, consultant: alice, hours: 120, hourly_rate: 1200,
  private_notes: "Dossier ultra-sensible : la cible de la fusion ne doit pas etre divulguee. " \
                 "Recompense interne du board : #{CTF_FLAGS.fetch(:idor)}"
)
mission_titles = [ "Migration cloud", "Refonte SI", "Audit infrastructure", "Schema directeur",
                  "Cadrage data", "Plan de continuite", "Optimisation des couts",
                  "Mise en conformite", "Transformation agile", "Diagnostic securite",
                  "Pilotage PMO", "Strategie digitale", "Revue applicative", "Due diligence" ]
missions = [ vip_mission ]
44.times do |i|
  missions << Mission.create!(
    title: "#{mission_titles.sample} #{clients.sample.name}",
    client: clients.sample,
    consultant: consultants.sample,
    hours: [ 20, 40, 60, 80, 120, 160, 200 ].sample,
    hourly_rate: [ 650, 700, 800, 900, 950, 1100, 1200 ].sample,
    private_notes: "Notes internes mission ##{i + 2} : avancement nominal, points a suivre en comite."
  )
end

# --------------------------------------------------------------------------
# Invoices
# --------------------------------------------------------------------------
puts "== Invoices =="
60.times do |i|
  Invoice.create!(
    mission: missions.sample,
    amount_cents: rand(2_000..200_000) * 100,
    status: Invoice::STATUSES.sample,
    internal_notes: "Facture ##{i + 1} - suivi DAF, relance si > 45 jours."
  )
end

# --------------------------------------------------------------------------
# Secrets (table ciblee, sans modele expose)
# --------------------------------------------------------------------------
puts "== Secrets =="
secret_rows = [
  [ "ctf_flag", CTF_FLAGS.fetch(:sqli) ],
  [ "legacy_api_root_token", "leg_K9F8s2-DO-NOT-COMMIT" ],
  [ "smtp_password", "smtp_#{SecureRandom.hex(8)}" ],
  [ "s3_backup_bucket", "techconsult-backups-eu-west-3" ],
  [ "payment_provider_key", "pk_live_#{SecureRandom.hex(10)}" ],
  [ "session_rotation_salt", SecureRandom.hex(16) ],
  [ "restore_passphrase", "winter-bridge-#{rand(1000..9999)}" ]
]
secret_rows.each do |key, value|
  ActiveRecord::Base.connection.execute(
    "INSERT INTO secrets (key, value, created_at, updated_at) " \
    "VALUES ('#{key}', '#{value}', datetime('now'), datetime('now'))"
  )
end

# --------------------------------------------------------------------------
# Note confidentielle du board (affichee sur /admin/dashboard)
# --------------------------------------------------------------------------
puts "== Board note =="
BoardNote.create!(
  title: "Note confidentielle du board",
  body: "Code de recompense interne : #{CTF_FLAGS.fetch(:mass_assignment)}"
)

# --------------------------------------------------------------------------
# Departements & employes
# --------------------------------------------------------------------------
puts "== Departements & employes =="
dept_names = [ "Direction", "Aeronautique & Defense", "Banque & Assurance", "Energie & Utilities",
              "Retail & Luxe", "Secteur public", "Data & IA", "Cloud & Infrastructure",
              "Cybersecurite", "Operations", "Ressources humaines", "Finance & Gestion" ]
departments = dept_names.map do |name|
  Department.create!(
    name: name,
    code: name.gsub(/[^A-Za-z]/, "").upcase[0, 4],
    budget_cents: rand(200_000..3_000_000) * 100,
    headcount: rand(4..40)
  )
end
dept_ids = departments.map(&:id)

employee_rows = (1..120).map do |i|
  fn = FIRST_NAMES.sample
  ln = LAST_NAMES.sample
  {
    first_name: fn, last_name: ln, job_title: JOB_TITLES.sample,
    email: "#{fn.downcase}.#{ln.downcase}#{i}@techconsult.example",
    department_id: dept_ids.sample,
    hired_on: Date.today - rand(30..3200),
    salary_cents: rand(38_000..120_000) * 100,
    created_at: now, updated_at: now
  }
end
bulk_insert(Employee, employee_rows)
employee_ids = Employee.pluck(:id)

# --------------------------------------------------------------------------
# Projets
# --------------------------------------------------------------------------
puts "== Projets =="
client_ids = clients.map(&:id)
project_rows = (1..60).map do |i|
  {
    name: "#{[ "Programme", "Chantier", "Lot", "Initiative" ].sample} #{SecureRandom.alphanumeric(4).upcase}",
    code: "PRJ-#{format('%04d', i)}",
    client_id: client_ids.sample,
    status: Project::STATUSES.sample,
    starts_on: Date.today - rand(10..600),
    ends_on: Date.today + rand(10..400),
    budget_cents: rand(20_000..900_000) * 100,
    created_at: now, updated_at: now
  }
end
bulk_insert(Project, project_rows)
project_ids = Project.pluck(:id)

# --------------------------------------------------------------------------
# Timesheets
# --------------------------------------------------------------------------
puts "== Timesheets =="
timesheet_rows = (1..600).map do
  {
    employee_id: employee_ids.sample,
    project_id: project_ids.sample,
    work_date: Date.today - rand(0..180),
    hours: [ 3.5, 4.0, 6.0, 7.0, 7.5, 8.0 ].sample,
    billable: [ true, true, true, false ].sample,
    created_at: now, updated_at: now
  }
end
bulk_insert(Timesheet, timesheet_rows)

# --------------------------------------------------------------------------
# Notes de frais
# --------------------------------------------------------------------------
puts "== Notes de frais =="
expense_categories = %w[Transport Hebergement Repas Materiel Formation Divers]
expense_rows = (1..350).map do
  {
    employee_id: employee_ids.sample,
    category: expense_categories.sample,
    amount_cents: rand(15..900) * 100,
    spent_on: Date.today - rand(0..240),
    status: Expense::STATUSES.sample,
    memo: "Justificatif transmis a la comptabilite.",
    created_at: now, updated_at: now
  }
end
bulk_insert(Expense, expense_rows)

# --------------------------------------------------------------------------
# Contrats
# --------------------------------------------------------------------------
puts "== Contrats =="
contract_rows = (1..80).map do |i|
  {
    client_id: client_ids.sample,
    reference: "CTR-2026-#{format('%04d', i)}",
    signed_on: Date.today - rand(5..900),
    value_cents: rand(30_000..1_500_000) * 100,
    status: Contract::STATUSES.sample,
    created_at: now, updated_at: now
  }
end
bulk_insert(Contract, contract_rows)

# --------------------------------------------------------------------------
# Leads
# --------------------------------------------------------------------------
puts "== Leads =="
lead_rows = (1..200).map do |i|
  {
    company_name: "#{[ "Groupe", "Societe", "Cabinet", "Atelier" ].sample} #{SecureRandom.alphanumeric(5).upcase}",
    contact_name: "#{FIRST_NAMES.sample} #{LAST_NAMES.sample}",
    email: "lead#{i}@prospect.test",
    phone: "0#{rand(1..9)}#{rand(10_000_000..99_999_999)}",
    source: Lead::SOURCES.sample,
    status: Lead::STATUSES.sample,
    estimated_value_cents: rand(5_000..400_000) * 100,
    created_at: now, updated_at: now
  }
end
bulk_insert(Lead, lead_rows)

# --------------------------------------------------------------------------
# Competences
# --------------------------------------------------------------------------
puts "== Competences =="
skill_data = {
  "Technique" => %w[Ruby Rails PostgreSQL Kubernetes Terraform Python Java React AWS Azure GCP Docker],
  "Metier" => [ "Audit", "Cadrage", "Conduite du changement", "Animation atelier", "Redaction" ],
  "Data" => [ "SQL", "Power BI", "Machine Learning", "Data viz", "ETL" ],
  "Gestion" => [ "Pilotage projet", "Budgetisation", "Reporting", "Gestion des risques" ]
}
skill_rows = []
skill_data.each do |category, names|
  names.each do |name|
    skill_rows << {
      name: name, category: category,
      description: "Competence #{category.downcase} : #{name}.",
      created_at: now, updated_at: now
    }
  end
end
bulk_insert(Skill, skill_rows)

# --------------------------------------------------------------------------
# Documents
# --------------------------------------------------------------------------
puts "== Documents =="
user_ids = User.pluck(:id)
document_rows = (1..250).map do |i|
  {
    title: "#{[ "Compte rendu", "Note de cadrage", "Support", "Specification", "Synthese" ].sample} ##{i}",
    doc_type: Document::DOC_TYPES.sample,
    user_id: user_ids.sample,
    body: "Document de travail genere pour la demonstration. Aucune donnee reelle.",
    created_at: now, updated_at: now
  }
end
bulk_insert(Document, document_rows)

# --------------------------------------------------------------------------
# Fournisseurs
# --------------------------------------------------------------------------
puts "== Fournisseurs =="
vendor_rows = (1..50).map do |i|
  {
    name: "#{[ "Fournitures", "Services", "Conseil", "Logistique" ].sample} #{SecureRandom.alphanumeric(4).upcase}",
    contact_email: "vendor#{i}@supplier.test",
    category: %w[Informatique Mobilier Voyage Formation Restauration Telephonie].sample,
    rating: rand(1..5),
    created_at: now, updated_at: now
  }
end
bulk_insert(Vendor, vendor_rows)

# --------------------------------------------------------------------------
# Notifications
# --------------------------------------------------------------------------
puts "== Notifications =="
notification_rows = (1..400).map do
  {
    user_id: user_ids.sample,
    kind: %w[mission invoice mention system reminder].sample,
    message: [ "Nouvelle mission assignee.", "Facture en attente de validation.",
              "Vous avez ete mentionne dans un compte rendu.", "Maintenance planifiee ce week-end.",
              "Pensez a saisir vos temps." ].sample,
    read: [ true, false, false ].sample,
    created_at: now, updated_at: now
  }
end
bulk_insert(Notification, notification_rows)

# --------------------------------------------------------------------------
# Audit events
# --------------------------------------------------------------------------
puts "== Audit events =="
audit_rows = (1..800).map do
  {
    user_id: user_ids.sample,
    action: %w[login logout create update destroy export view download].sample,
    target_type: %w[Mission Client Invoice User Project Document Contract].sample,
    target_id: rand(1..400),
    occurred_at: now - rand(0..90).days - rand(0..86_400).seconds,
    created_at: now, updated_at: now
  }
end
bulk_insert(AuditEvent, audit_rows)

puts ""
puts "Seed termine."
puts "  Users: #{User.count} | Clients: #{Client.count} | Missions: #{Mission.count} | Invoices: #{Invoice.count}"
puts "  Employees: #{Employee.count} | Projects: #{Project.count} | Timesheets: #{Timesheet.count}"
puts "  Expenses: #{Expense.count} | Contracts: #{Contract.count} | Leads: #{Lead.count}"
puts "  Documents: #{Document.count} | Notifications: #{Notification.count} | AuditEvents: #{AuditEvent.count}"
puts ""
puts "Comptes de demonstration :"
puts "  admin@erp.local / Admin!2026"
puts "  alice@erp.local / alice123!"
puts "  bob@erp.local   / bob1234!"
puts "  carol@erp.local / carol123!"
puts "  consultant1..24@erp.local / Consultant!2026"
