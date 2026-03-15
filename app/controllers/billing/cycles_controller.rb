module Billing
  class CyclesController < ApplicationController
    before_action :set_billing_cycle, only: [:show, :invoice, :generate_invoice, :send_payment_link]
    
    def index
      @billing_cycles = @current_organization.billing_cycles
        .order(year: :desc, month: :desc)
        .page(params[:page])
    end
    
    def show
      @new_member_charges = @billing_cycle.new_member_charges.includes(:member)
      @payment = @billing_cycle.payments.last
    end
    
    def invoice
      respond_to do |format|
        format.html
        format.pdf do
          pdf_data = Billing::InvoiceGenerator.new(@billing_cycle).generate
          send_data pdf_data,
                    filename: "invoice-#{@billing_cycle.invoice_number}.pdf",
                    type: "application/pdf",
                    disposition: "inline"
        end
      end
    end
    
    def generate_invoice
      if @billing_cycle.pending?
        @billing_cycle.generate_invoice
        redirect_to billing_cycle_path(@billing_cycle), notice: 'Invoice generated successfully!'
      else
        redirect_to billing_cycle_path(@billing_cycle), alert: 'Invoice already generated!'
      end
    end
    
    def send_payment_link
      if @billing_cycle.invoiced?
        payment = PaymentService.new(@billing_cycle).create_payment_order
        redirect_to billing_cycle_path(@billing_cycle), notice: 'Payment link sent successfully!'
      else
        redirect_to billing_cycle_path(@billing_cycle), alert: 'Please generate invoice first!'
      end
    end
    
    private
    
    def set_billing_cycle
      @billing_cycle = @current_organization.billing_cycles.find(params[:id])
    end
  end
end
