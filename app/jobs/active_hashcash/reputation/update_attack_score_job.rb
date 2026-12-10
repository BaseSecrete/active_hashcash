# frozen_string_literal: true

module ActiveHashcash
  module Reputation
    class UpdateAttackScoreJob < UpdateScoreJob
      SOURCES = [
        Source::SimpleList.new("https://iplists.firehol.org/files/firehol_level1.netset", attack: 100),
        Source::SimpleList.new("https://iplists.firehol.org/files/firehol_level2.netset", attack: 75),
        Source::SimpleList.new("https://iplists.firehol.org/files/firehol_level3.netset", attack: 50),
        Source::SimpleList.new("https://iplists.firehol.org/files/firehol_level4.netset", attack: 25),
        Source::SimpleList.new("https://netapi.com/api2/?method=compromised&dataset_type=ip&category=C", attack: 100),
        Source::SimpleList.new("https://netapi.com/api2/?method=compromised&dataset_type=ip-all&window=30d&category=C", attack: 50),
        Source::Nerd.new("https://nerd.cesnet.cz/nerd/data/ip_category_table.csv"),
      ].freeze
    end
  end
end
