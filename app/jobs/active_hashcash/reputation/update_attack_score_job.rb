# frozen_string_literal: true

module ActiveHashcash
  module Reputation
    class UpdateAttackScoreJob < UpdateScoreJob
      # Higher scores first so upsert_score keeps the max via uniq.
      URLS = {
        "https://iplists.firehol.org/files/firehol_level1.netset" => 100,
        "https://iplists.firehol.org/files/firehol_level2.netset" => 75,
        "https://iplists.firehol.org/files/firehol_level3.netset" => 50,
        "https://iplists.firehol.org/files/firehol_level4.netset" => 25,
        "https://netapi.com/api2/?method=compromised&dataset_type=ip&category=C" => 100,
        "https://netapi.com/api2/?method=compromised&dataset_type=ip-all&window=30d&category=C" => 50
      }.freeze
    end
  end
end
