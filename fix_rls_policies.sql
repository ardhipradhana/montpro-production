-- Fix Missing RLS Policies Migration
-- This migration adds missing DELETE and other CRUD policies

-- Add missing DELETE policies
CREATE POLICY "Users can delete gl_accounts in their organization" ON gl_accounts
    FOR DELETE USING (organization_id = get_user_organization_id(auth.uid()));

CREATE POLICY "Users can delete ai_forecasts in their organization" ON ai_forecasts
    FOR DELETE USING (organization_id = get_user_organization_id(auth.uid()));

CREATE POLICY "Users can delete budgets in their organization" ON budgets
    FOR DELETE USING (organization_id = get_user_organization_id(auth.uid()));

CREATE POLICY "Users can delete scenario_analysis in their organization" ON scenario_analysis
    FOR DELETE USING (organization_id = get_user_organization_id(auth.uid()));

CREATE POLICY "Users can delete starting_cash in their organization" ON starting_cash
    FOR DELETE USING (organization_id = get_user_organization_id(auth.uid()));

-- Add missing policies for budget_metadata
CREATE POLICY "Users can insert budget_metadata in their organization" ON budget_metadata
    FOR INSERT WITH CHECK (budget_id IN (
        SELECT id FROM budgets WHERE organization_id = get_user_organization_id(auth.uid())
    ));

CREATE POLICY "Users can update budget_metadata in their organization" ON budget_metadata
    FOR UPDATE USING (budget_id IN (
        SELECT id FROM budgets WHERE organization_id = get_user_organization_id(auth.uid())
    ));

CREATE POLICY "Users can delete budget_metadata in their organization" ON budget_metadata
    FOR DELETE USING (budget_id IN (
        SELECT id FROM budgets WHERE organization_id = get_user_organization_id(auth.uid())
    ));

-- Add missing policies for activity_logs (if needed for user operations)
CREATE POLICY "Users can insert activity_logs in their organization" ON activity_logs
    FOR INSERT WITH CHECK (organization_id = get_user_organization_id(auth.uid()));

-- Add missing UPDATE policy for ai_forecasts
CREATE POLICY "Users can update ai_forecasts in their organization" ON ai_forecasts
    FOR UPDATE USING (organization_id = get_user_organization_id(auth.uid()));

-- Add missing UPDATE and DELETE policies for chat_history
CREATE POLICY "Users can update chat_history in their organization" ON chat_history
    FOR UPDATE USING (organization_id = get_user_organization_id(auth.uid()));

CREATE POLICY "Users can delete chat_history in their organization" ON chat_history
    FOR DELETE USING (organization_id = get_user_organization_id(auth.uid()));

-- Grant necessary permissions
GRANT DELETE ON gl_accounts TO authenticated;
GRANT DELETE ON ai_forecasts TO authenticated;
GRANT DELETE ON budgets TO authenticated;
GRANT DELETE ON scenario_analysis TO authenticated;
GRANT DELETE ON starting_cash TO authenticated;
GRANT ALL ON budget_metadata TO authenticated;
GRANT INSERT ON activity_logs TO authenticated;
GRANT UPDATE ON ai_forecasts TO authenticated;
GRANT UPDATE, DELETE ON chat_history TO authenticated;
