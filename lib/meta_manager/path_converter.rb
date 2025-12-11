# frozen_string_literal: true

module MetaManager
  class PathConverter
    MIRROR_BASE = '.meta-manager/mirror'

    # Convert from expanded path to contracted path
    # Example: TOPFOLDER/.meta-manager/.file__CHILDFILE.ext/styler.json.ld
    #       -> .meta-manager/mirror/.folder__TOPFOLDER/.file__CHILDFILE.ext/styler.json.ld
    def self.to_contracted(expanded_path)
      # Extract the directory path and metadata directory name
      parts = expanded_path.split('/')
      
      # Find the .meta-manager directory index
      meta_index = parts.index('.meta-manager')
      return nil unless meta_index
      
      # Get the parent directories before .meta-manager
      parent_dirs = parts[0...meta_index]
      
      # Get the metadata directory and remaining path
      metadata_parts = parts[(meta_index + 1)..-1]
      
      # Build contracted path
      contracted_parts = [MIRROR_BASE]
      
      # Add folder prefixes for each parent directory
      parent_dirs.each do |dir|
        next if dir == '.' || dir.empty?
        contracted_parts << ".folder__#{dir}"
      end
      
      # Add the metadata directory and file
      contracted_parts.concat(metadata_parts)
      
      contracted_parts.join('/')
    end

    # Convert from contracted path to expanded path
    # Example: .meta-manager/mirror/.folder__TOPFOLDER/.file__CHILDFILE.ext/styler.json.ld
    #       -> TOPFOLDER/.meta-manager/.file__CHILDFILE.ext/styler.json.ld
    def self.to_expanded(contracted_path)
      # Remove the mirror base
      relative_path = contracted_path.sub(/^#{Regexp.escape(MIRROR_BASE)}\//, '')
      
      parts = relative_path.split('/')
      
      # Extract folder hierarchy and metadata directory
      expanded_parts = []
      metadata_index = nil
      
      parts.each_with_index do |part, index|
        if part.start_with?('.folder__')
          # This is a folder in the hierarchy
          expanded_parts << part.sub(/^\.folder__/, '')
        elsif part.start_with?('.file__') || part.start_with?('.folder__')
          # This is the metadata directory
          metadata_index = index
          break
        end
      end
      
      # Build expanded path
      if expanded_parts.empty?
        # Top-level file/folder
        result = ['.meta-manager'] + parts[metadata_index..-1]
      else
        # Nested file/folder
        result = expanded_parts + ['.meta-manager'] + parts[metadata_index..-1]
      end
      
      result.join('/')
    end
  end
end
