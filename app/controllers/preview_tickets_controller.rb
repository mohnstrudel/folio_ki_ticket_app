class PreviewTicketsController < ApplicationController
  def show
    @ticket = FolioPreview.new(visible_brands).tickets.find { |ticket| ticket[:id] == params[:id] }
    head :not_found unless @ticket
  end
end
