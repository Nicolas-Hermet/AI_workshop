# frozen_string_literal: true

# Valeurs des flags du CTF.
#
# Ce fichier est volontairement gitignore (voir .gitignore) : les flags ne
# doivent jamais apparaitre dans un fichier versionne. db/seeds.rb le charge
# au runtime.
#
# Modele a versionner : db/seeds/flags.example.rb
CTF_FLAGS = {
  mass_assignment: "FLAG{madeleine}",
  idor:            "FLAG{carambar}",
  sqli:            "FLAG{macaron}",
  api:             "FLAG{calisson}"
}.freeze
