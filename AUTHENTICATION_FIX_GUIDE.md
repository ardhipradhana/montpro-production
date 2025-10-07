# Authentication & RLS Policy Fix Guide

## 🚨 Root Cause Analysis

Your RLS policy violations are caused by **authentication context loss** in service files. Here's what's happening:

### Problems Identified:

1. **Inconsistent Client Creation**: Services mix `createClientComponentClient()` and `createClient()` 
2. **Lost Session Context**: `createClient()` doesn't inherit auth session from `SessionContextProvider`
3. **Server/Client Context Confusion**: Services run in different contexts but use wrong client types
4. **Missing Organization Validation**: No verification that users belong to requested organizations

## 🔧 Immediate Fixes Applied

### 1. Fixed Financial Transaction Service
- ✅ Updated to use consistent authenticated client
- ✅ Replaced all `createClient()` calls with `getAuthenticatedClient()`
- ✅ Added proper error handling for authentication failures

### 2. Created SupabaseService Helper
- ✅ New `/src/lib/supabaseService.ts` with proper auth context management
- ✅ Client/server context detection
- ✅ Built-in user validation and organization verification

## 📋 Next Steps Required

### Step 1: Apply Missing RLS Policies
```bash
# Apply the missing policies I created
psql -h your-supabase-host -d postgres -U postgres < fix_rls_policies.sql
```

### Step 2: Update All Service Files
Replace the authentication pattern in these files:

**Files to Update:**
- `/src/service/ap-ar/service.ts` 
- `/src/service/budget/service.ts`
- `/src/service/balance-sheet/service.ts`
- `/src/service/ai-forecast/service.ts` (CRITICAL - has hardcoded user ID!)

**Replace this pattern:**
```typescript
import createClient from '@/lib/supabaseClient';
const supabase = createClient();
```

**With this pattern:**
```typescript
import { SupabaseService } from '@/lib/supabaseService';
// Then use: SupabaseService.executeWithAuth() for all operations
```

### Step 3: Fix AI Forecast Service (Critical)
The file `/src/service/ai-forecast/service.ts` has a **hardcoded user ID**:
```typescript
.eq('user_id', "6545b7a8-86e8-4da4-afea-ea672b595bf5") // ❌ REMOVE THIS
```

### Step 4: Update Component Usage
In your React components, replace:
```typescript
// OLD - loses auth context
const result = await FinancialTransactionService.getTransactions(orgId);

// NEW - maintains auth context  
const result = await FinancialTransactionService.getTransactions(orgId);
```

## 🛡️ Best Practices Going Forward

### 1. Use Consistent Authentication
```typescript
// ✅ For client components
import { SupabaseService } from '@/lib/supabaseService';

const result = await SupabaseService.executeWithAuth(async (supabase, context) => {
  return supabase.from('table').select('*').eq('organization_id', context.organizationId);
});
```

### 2. Server-Side Operations
```typescript
// ✅ For server components/API routes
import { getSupabaseServer } from '@/lib/supabaseServer';

const supabase = await getSupabaseServer(cookies());
```

### 3. Component Integration
```typescript
// ✅ In React components with SessionContextProvider
import { useSupabaseClient, useUser } from '@supabase/auth-helpers-react';

const supabase = useSupabaseClient();
const user = useUser();
```

## 🔍 Testing Your Fixes

### 1. Test Authentication
```typescript
// Add this to a component to test auth context
const testAuth = async () => {
  try {
    const context = await SupabaseService.validateUserContext();
    console.log('✅ Auth working:', context);
  } catch (error) {
    console.error('❌ Auth failed:', error);
  }
};
```

### 2. Monitor RLS Policies
```sql
-- Run this in your Supabase SQL editor to check policy violations
SELECT 
  schemaname, tablename, policyname, 
  CASE WHEN qual IS NOT NULL THEN 'Has WHERE clause' ELSE 'No WHERE clause' END as has_where,
  CASE WHEN with_check IS NOT NULL THEN 'Has CHECK clause' ELSE 'No CHECK clause' END as has_check
FROM pg_policies 
WHERE schemaname = 'public' 
ORDER BY tablename, policyname;
```

## 🚨 Critical Actions Required

1. **Immediately fix ai-forecast service** - remove hardcoded user ID
2. **Apply RLS policy fixes** - use the `fix_rls_policies.sql` file
3. **Update all service files** - replace authentication patterns
4. **Test user flows** - ensure onboarding creates proper user_profiles entries

## 📞 If You're Still Getting Errors

1. Check browser console for authentication errors
2. Verify your `.env` variables are correct
3. Ensure your Supabase project is not paused/removed
4. Test the diagnostic queries in `debug_rls_policies.sql`

The main issue was that your services were creating "anonymous" Supabase clients that don't inherit the authenticated session from your React app's `SessionContextProvider`. This fix ensures all database operations maintain proper authentication context.
