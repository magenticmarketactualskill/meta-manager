# frozen_string_literal: true

require 'find'
require 'fileutils'

module MetaManager
  class Expander
    MIRROR_PATH = '.meta-manager/mirror'

    def initialize
      @config = Config.load
    end

    def execute
      raise "Repository is already in EXPANDED state" if @config.state == 'EXPANDED'
      raise "Mirror directory not found at #{MIRROR_PATH}" unless Dir.exist?(MIRROR_PATH)

      metadata_files = find_metadata_files
      
      if metadata_files.empty?
        puts "No metadata files found to expand"
      else
        metadata_files.each do |contracted_path|
          expanded_path = PathConverter.to_expanded(contracted_path)
          move_file(contracted_path, expanded_path)
        end
        puts "Expanded #{metadata_files.size} metadata file(s)"
      end

      # Clean up empty mirror directory
      cleanup_mirror_directory

      @config.update_state('EXPANDED')
    end

    private

    def find_metadata_files
      files = []
      return files unless Dir.exist?(MIRROR_PATH)
      
      Find.find(MIRROR_PATH) do |path|
        files << path if File.file?(path) && path.end_with?('.json.ld')
      end
      files
    end

    def move_file(source, destination)
      # Create destination directory if it doesn't exist
      dest_dir = File.dirname(destination)
      FileUtils.mkdir_p(dest_dir)

      # Move the file
      FileUtils.mv(source, destination, verbose: false)
    rescue Errno::EACCES => e
      raise "Permission denied: #{e.message}"
    rescue => e
      raise "Failed to move #{source} to #{destination}: #{e.message}"
    end

    def cleanup_mirror_directory
      # Remove empty directories in mirror, then the mirror itself
      if Dir.exist?(MIRROR_PATH)
        Find.find(MIRROR_PATH) do |path|
          if File.directory?(path) && path != MIRROR_PATH
            begin
              Dir.rmdir(path) if Dir.empty?(path)
            rescue Errno::ENOTEMPTY
              # Directory not empty, skip
            end
          end
        end
        
        # Try to remove the mirror directory itself
        begin
          FileUtils.rm_rf(MIRROR_PATH) if Dir.exist?(MIRROR_PATH)
        rescue => e
          # If we can't remove it, that's okay
        end
      end
    end
  end
end
