# frozen_string_literal: true

require 'json'
require 'fileutils'

module MetaManager
  class Config
    CONFIG_PATH = '.meta-manager/config.json'

    attr_reader :metalabels, :state, :sc_uri, :tool_uris

    def initialize(data)
      @metalabels = data['metalabels'] || []
      @state = data['state']
      @sc_uri = data['sc_uri']
      @tool_uris = normalize_tool_uris(data['tool_uris'])
    end

    def self.load
      raise "Configuration file not found at #{CONFIG_PATH}" unless File.exist?(CONFIG_PATH)
      
      data = JSON.parse(File.read(CONFIG_PATH))
      new(data)
    rescue JSON::ParserError => e
      raise "Invalid JSON in configuration file: #{e.message}"
    end

    def self.initialize_config(sc_uri:, tool_prefix:, tool_uri:)
      FileUtils.mkdir_p('.meta-manager')
      
      config_data = {
        'metalabels' => [],
        'state' => 'EXPANDED',
        'sc_uri' => sc_uri,
        'tool_uris' => {
          'prefix' => tool_prefix,
          'uri' => tool_uri
        }
      }
      
      File.write(CONFIG_PATH, JSON.pretty_generate(config_data))
    end

    def save
      data = {
        'metalabels' => @metalabels,
        'state' => @state,
        'sc_uri' => @sc_uri,
        'tool_uris' => @tool_uris
      }
      File.write(CONFIG_PATH, JSON.pretty_generate(data))
    end

    def update_state(new_state)
      raise "Invalid state: #{new_state}" unless ['EXPANDED', 'CONTRACTED'].include?(new_state)
      @state = new_state
      save
    end

    def tool_prefixes
      if @tool_uris.is_a?(Array)
        @tool_uris.map { |t| t['prefix'] }
      else
        [@tool_uris['prefix']]
      end
    end

    private

    def normalize_tool_uris(tool_uris)
      return [] if tool_uris.nil?
      tool_uris.is_a?(Array) ? tool_uris : [tool_uris]
    end
  end
end
