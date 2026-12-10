# frozen_string_literal: true

module ActiveHashcash
  module Reputation
    class UpdateAbuseScoreJob < UpdateScoreJob
      SOURCES = [
        Source::SimpleList.new("https://iplists.firehol.org/files/firehol_abusers_1d.netset", abuse: 100),
        Source::SimpleList.new("https://iplists.firehol.org/files/abuseipdb_1d.ipset", abuse: 100),
        Source::SimpleList.new("https://netapi.com/api2/?method=compromised&dataset_type=ip&category=B,D", abuse: 100),
        Source::SimpleList.new("https://iplists.firehol.org/files/firehol_abusers_30d.netset", abuse: 50),
        Source::SimpleList.new("https://iplists.firehol.org/files/abuseipdb_30d.ipset", abuse: 50),
        Source::SimpleList.new("https://netapi.com/api2/?method=compromised&dataset_type=ip-all&window=30d&category=B,D", abuse: 50),
        Source::Nerd.new("https://nerd.cesnet.cz/nerd/data/ip_category_table.csv"),
      ].freeze
    end
  end
end
