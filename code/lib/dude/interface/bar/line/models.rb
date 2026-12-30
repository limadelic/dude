require_relative 'format'
require_relative '../../../claude/account'
require_relative '../../../usage/families'

module Dude
  module Interface
    class Bar
      module Line
        class Models
          include Format
          Account = Claude::Account
          ALL = Usage::Families::ALL

          def initialize(session, counts, account = Account.new(session))
            @session = session
            @counts = counts
            @account = account
          end

          def to_s
            return fallback if no_plan?

            personal
          end

          def no_plan?
            !@account.subscription?
          end

          def personal
            return fallback if @counts.empty?

            usage_share(@counts)
          end

          private

          def fallback
            model_emoji(current) || ''
          end

          def usage_share(counts)
            total = counts.values.sum
            emoji_counts = ranked(counts, total)
            fit(emoji_counts, counts)
              .map { |model_name, count| render_model(model_name, count) }.join
          end

          def ranked(counts, total)
            counts.sort_by.with_index { |(_, count), index| [-count, index] }
              .each_with_object([]) do |(model_name, count), result|
                result << [model_name, tenths(count, total)]
              end
          end

          def tenths(count, total)
            ((count * 100 / total) / 10.0).round
          end

          def fit(emoji_counts, counts)
            filtered = used(emoji_counts, counts)
            adjusted = add_minimums(filtered)
            balance(adjusted, adjusted.map(&:last).sum)
          end

          def used(emoji_counts, counts)
            emoji_counts.select do |model_name, _|
              has_usage(counts, model_name)
            end
          end

          def add_minimums(emoji_counts)
            emoji_counts.map do |model_name, count|
              with_minimum(model_name, count)
            end
          end

          def has_usage(counts, model_name)
            counts[model_name] > 0
          end

          def with_minimum(model_name, count)
            [model_name, [count, 1].max]
          end

          def balance(adjusted, current_sum)
            fill(adjusted, current_sum) if current_sum < 10
            trim(adjusted, current_sum) if current_sum > 10
            adjusted
          end

          def fill(adjusted, current_sum)
            capacity = 10 - current_sum
            capacity.times { |i| adjusted[i % adjusted.size][1] += 1 }
          end

          def trim(adjusted, current_sum)
            idx = 0
            (current_sum - 10).times do
              idx += 1 until adjusted[idx % adjusted.size][1] > 1
              adjusted[idx % adjusted.size][1] -= 1; idx += 1
            end
          end

          def render_model(model_name, emoji_count)
            emoji = model_emoji(model_name)
            is_current = current == model_name
            emoji_group(emoji, emoji_count, is_current, COLORS[:green])
          end

          def model_emoji(model_name)
            ALL
              .find { |family_name, _emoji| family_name == model_name }
              &.[](1)
          end

          def current
            model_id = @session.dig('model', 'id') || ''
            ALL
              .find { |family_name, _emoji| model_id.include?(family_name) }
              &.[](0)
          end
        end
      end
    end
  end
end
