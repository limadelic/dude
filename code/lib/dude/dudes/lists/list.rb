require_relative '../../loops/agents'
require_relative '../aside'
require_relative '../parentage'
require_relative '../../dom/assignment'
require_relative '../../dom/jobs/rank'
require_relative '../../dom/store'
require_relative '../../transcript/dude_registry'
require_relative '../../job/reader'
require_relative 'dons'
require_relative 'keep'
require_relative 'no_dom'
require_relative 'predicates'
require_relative 'selector'
require_relative 'session_colors'

module Dude
  module Dudes
    module Lists
      class List
        EVERY = Keep.new([])

        def initialize(
          agents = Loops::Agents.new,
          store = Dom::Store.new,
          registry = Transcript::DudeRegistry.new.tap(&:load),
          jobs = Job::Reader.new,
          struck: false
        )
          @agents = agents
          @store = store
          @registry = registry
          @jobs = jobs
          @struck = struck
        end

        def call(type = nil, minus: [], **query)
          text(blocks(type, minus: minus, **query))
        end

        def blocks(type = nil, minus: [], **query)
          kept = subtract(of(type: type, **query), minus)
          doms, rows, placed = gather(kept)
          no_dom = NoDom.new(doms)
          pairs = roster_rows(nil, rows, kept) + live_pairs(placed, nil)
          no_dom.head(pairs) +
            dom_blocks(doms, rows, placed, kept) + no_dom.tail(pairs)
        end

        def counts
          doms, rows, placed = gather(EVERY)
          doms.to_h do |dom|
            [dom['name'], dom_lines(dom, rows, placed, EVERY).size]
          end
        end

        def dons(name = nil, minus: [])
          doms, rows, = gather(EVERY)
          lookup.lines(doms, rows, @colors, name, subtract(EVERY, minus))
        end

        private

        def text(blocks)
          blocks.flat_map { |header, pairs| [*header, *pairs.map(&:last)] }
            .join("\n")
        end

        def subtract(kept, minus) =
          minus.reduce(kept) { |acc, group| acc.without(of(**group)) }

        def gather(kept)
          @colors = SessionColors.new(@jobs.call)
          doms = @store.load
          rows = @agents.rows('--all')
          @known = [*doms.map { |dom| dom['name'] }, *@registry.all_doms.keys]
          [doms, rows, unlisted(rows, kept, Dom::Assignment.new(doms))]
        end

        def unlisted(rows, kept, assignment)
          rows.reject { |row| @registry.roster.key?(row['name']) }
            .reject { |row| Aside.hidden?(@registry, rows, row) }
            .select { |row| kept.call(row['name'], assignment.dom_of(row)) }
            .group_by { |row| assignment.dom_of(row) }
        end

        def dom_blocks(doms, rows, placed, kept)
          byname = @registry.all_doms
            .to_h { |name, row| [name, row.merge('name' => name)] }
            .merge(doms.to_h { |dom| [dom['name'], dom] })
          dom_order(doms, placed, kept, rows).flat_map do |name|
            dom = byname.fetch(name, { 'name' => name })
            dom_block(dom, rows, placed, kept)
          end
        end

        def dom_order(doms, placed, kept, rows)
          rostered = listed(rows, kept).keys.filter_map { |name| dom_of(name) }
          names = doms.map { |d| d['name'] }
          Dom::Store.order(rostered | (names & placed.keys))
        end

        def dom_block(dom, rows, placed, kept)
          lines = dom_lines(dom, rows, placed, kept)
          lines.empty? ? [] : [[Dom::Store.header(dom, dom['name']), lines]]
        end

        def dom_lines(dom, rows, placed, kept)
          live = live_pairs(placed, dom['name'])
          (roster_rows(dom['name'], rows, kept) + live)
            .sort_by { |key, _| Dom::Jobs::Rank.of(key, lookup.don(dom)) }
        end

        def listed(rows, kept)
          roster_kept = @struck ? kept : kept.with(predicates.of_live(rows))
          shown.select { |name, _| roster_kept.call(name, dom_of(name)) }
        end

        def dom_of(name) = (@known & [parentage.dom(name)]).first

        def parentage = @parentage ||= Parentage.new(shown)

        def shown = @struck ? @registry.known_rows : @registry.plain_roster

        def roster_rows(dom, rows, kept)
          listed(rows, kept.with(predicates.of_dom(dom))).map do |name, data|
            live = rows.find { |row| row['name'] == name }
            [name, @colors.roster_line(name, data, live)]
          end
        end

        def live_pairs(placed, name)
          placed.fetch(name, []).map { |row| [row['name'], live_line(row)] }
        end

        def live_line(row) = @colors.live(row)

        def of(**query) = Keep.new(predicates.call(**query))

        def predicates = @predicates ||=
                           Predicates.new(shown, lookup, parentage)

        def lookup = @dons ||= Dons.new(@registry, Sleep::Parked.new, parentage)
      end
    end
  end
end
