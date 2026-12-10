# frozen_string_literal: true

module ActiveHashcash
  module Reputation
    class UpdateAnonymousScoreJob < UpdateScoreJob
      SOURCES = [
        Source::SimpleList.new("https://iplists.firehol.org/files/firehol_anonymous.netset", anonymous: 25),
      ].freeze
    end
  end
end
