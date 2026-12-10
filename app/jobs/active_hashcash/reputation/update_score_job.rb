# frozen_string_literal: true

module ActiveHashcash
  module Reputation
    class UpdateScoreJob < ApplicationJob
      def perform
        entries = self.class::SOURCES.flat_map { |source| source.load.entries }
        scored = entries.filter_map do |entry|
          score = entry.public_send(score_name)
          [entry.ip, score] if score > 0
        end
        raise "Empty list" if scored.empty?
        addresses, ranges = scored.partition { |ip, _| ip.prefix == 32 }
        IPv4Address.transaction do
          IPv4Address.reset_score(score_name, addresses)
          IPv4Range.reset_score(score_name, ranges)
        end
      end

      def score_name
        self.class.name[/Update(\w*)ScoreJob/, 1].downcase.to_sym
      end
    end
  end
end
