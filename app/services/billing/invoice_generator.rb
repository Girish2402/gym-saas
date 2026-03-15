module Billing
  class InvoiceGenerator
    include ActionView::Helpers::NumberHelper

    def initialize(billing_cycle)
      @billing_cycle = billing_cycle
      @organization = billing_cycle.organization
      @pdf = Prawn::Document.new
    end

    def generate
      header
      billing_details
      line_items
      total_section
      footer
      
      @pdf.render
    end

    private

    def header
      # Logo and Company Name
      @pdf.font_size 24
      @pdf.text @organization.name, style: :bold
      @pdf.font_size 10
      @pdf.text @organization.address
      @pdf.text "Phone: #{@organization.phone}"
      @pdf.text "Email: #{@organization.email}"
      @pdf.move_down 20
      @pdf.stroke_horizontal_rule
      @pdf.move_down 20
    end

    def billing_details
      @pdf.float do
        @pdf.bounding_box([@pdf.bounds.width - 200, @pdf.cursor], width: 200) do
          @pdf.font_size 12
          @pdf.text "INVOICE", style: :bold, align: :right, size: 18
          @pdf.move_down 5
          @pdf.text "Invoice #: #{@billing_cycle.invoice_number}", align: :right
          @pdf.text "Date: #{Date.current.strftime('%B %d, %Y')}", align: :right
          @pdf.text "Billing Period: #{@billing_cycle.month}/#{@billing_cycle.year}", align: :right
          @pdf.text "Status: #{@billing_cycle.status.titleize.upcase}", align: :right, color: status_color
        end
      end

      @pdf.bounding_box([0, @pdf.cursor], width: 250) do
        @pdf.text "Bill To:", style: :bold
        @pdf.text @organization.name
        @pdf.text @organization.address
      end
      
      @pdf.move_down 40
    end

    def line_items
      @pdf.text "New Member Charges", style: :bold, size: 14
      @pdf.move_down 10

      headers = ["Member Name", "Join Date", "Plan", "Charge"]
      data = @billing_cycle.new_member_charges.includes(:member).map do |charge|
        [
          charge.member.full_name,
          charge.member.join_date.strftime('%b %d, %Y'),
          charge.member.active_subscription&.membership&.name || 'N/A',
          number_to_currency(50, unit: "Rs. ")
        ]
      end

      if data.empty?
        @pdf.text "No new members this month.", style: :italic
      else
        @pdf.table([headers] + data, header: true, width: @pdf.bounds.width) do
          row(0).font_style = :bold
          row(0).background_color = "F0F0F0"
          columns(3).align = :right
          self.header = true
          self.row_colors = ["FFFFFF", "F9FAFB"]
        end
      end
      
      @pdf.move_down 20
    end

    def total_section
      @pdf.bounding_box([@pdf.bounds.width - 250, @pdf.cursor], width: 250) do
        @pdf.stroke_horizontal_rule
        @pdf.move_down 10
        
        # Subtotal
        @pdf.text_box "Subtotal:", at: [0, @pdf.cursor], width: 100
        @pdf.text_box number_to_currency(@billing_cycle.total_amount, unit: "Rs. "), at: [100, @pdf.cursor], width: 150, align: :right
        @pdf.move_down 20
        
        # Tax (GST 18% example - configurable)
        tax = @billing_cycle.total_amount * 0.18
        @pdf.text_box "GST (18%):", at: [0, @pdf.cursor], width: 100
        @pdf.text_box number_to_currency(tax, unit: "Rs. "), at: [100, @pdf.cursor], width: 150, align: :right
        @pdf.move_down 20
        
        @pdf.stroke_horizontal_rule
        @pdf.move_down 10
        
        @pdf.font_size 16
        @pdf.text_box "Total:", at: [0, @pdf.cursor], width: 100, style: :bold
        @pdf.text_box number_to_currency(@billing_cycle.total_amount + tax, unit: "Rs. "), at: [100, @pdf.cursor], width: 150, align: :right, style: :bold
      end
    end

    def footer
      @pdf.move_down 50
      @pdf.font_size 10
      @pdf.text "Thank you for doing business with FitManage!", align: :center, color: "777777"
      @pdf.text "For support, email support@fitmanage.com", align: :center, color: "777777"
    end

    def status_color
      case @billing_cycle.status
      when 'paid' then "008000"
      when 'open' then "0000FF"
      when 'overdue' then "FF0000"
      else "555555"
      end
    end
  end
end
