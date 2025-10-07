# MontPro Financial Intelligence Dashboard

A production-ready Next.js 14 application migrated from static HTML, featuring real-time financial insights, cash flow management, and AI-powered analytics.

![Dashboard Preview](https://via.placeholder.com/800x400/1e293b/fbbf24?text=MontPro+Dashboard)

## 🚀 Features

- **Real-time Financial Metrics**: Cash balance, AR/AP tracking, revenue monitoring
- **Interactive Dashboard**: Responsive design with collapsible sidebar navigation
- **AP/AR Management**: Comprehensive invoice tracking with aging analysis
- **Cash Flow Forecasting**: Visual charts with burn rate and runway calculations
- **AI Assistant**: Intelligent chat interface for financial data analysis
- **Time Range Filtering**: Dynamic data views (7d, 30d, 90d, custom)
- **Supabase Integration**: Production-ready database with fallback mock data
- **Chart.js Integration**: Beautiful, interactive financial charts
- **TypeScript**: Full type safety throughout the application
- **Responsive Design**: Mobile-friendly interface with adaptive layouts

## 🛠 Tech Stack

- **Framework**: Next.js 14 with App Router
- **Language**: TypeScript
- **Styling**: Custom CSS (extracted from original HTML)
- **Database**: Supabase with SSR support
- **Charts**: Chart.js with data labels plugin
- **Icons**: Font Awesome 6.0
- **Fonts**: Inter (Google Fonts)
- **Export Libraries**: jsPDF, html2canvas, xlsx
- **Validation**: Zod for type validation

## 📁 Project Structure

```
montpro-app/
├── src/
│   ├── app/
│   │   ├── layout.tsx              # Root layout with fonts and meta
│   │   ├── page.tsx                # Main dashboard page
│   │   └── globals.css             # Global styles import
│   ├── components/
│   │   ├── Sidebar.tsx             # Navigation sidebar
│   │   ├── TopBar.tsx              # Page header
│   │   ├── MetricCard.tsx          # Financial metric display
│   │   ├── TimeSelector.tsx        # Time range selector
│   │   ├── Section.tsx             # Generic section wrapper
│   │   ├── APARTabs.tsx            # AP/AR tab switcher
│   │   ├── FinancialTable.tsx      # Invoice data table
│   │   ├── AgingSummary.tsx        # Aging analysis cards
│   │   ├── CashflowForecast.tsx    # Cash flow charts
│   │   ├── ChatDrawer.tsx          # AI assistant interface
│   │   ├── Modal.tsx               # Generic modal component
│   │   ├── MultiSelect.tsx         # Multi-select dropdown
│   │   └── Chart.tsx               # Chart.js wrapper
│   ├── lib/
│   │   ├── supabaseClient.ts       # Browser Supabase client
│   │   ├── supabaseServer.ts       # Server-side Supabase client
│   │   └── db/
│   │       ├── types.ts            # TypeScript interfaces
│   │       └── queries.ts          # Data access functions
│   └── styles/
│       └── globals.css             # All CSS from original HTML
├── public/
│   └── favicon.png                 # Application favicon
├── package.json                    # Dependencies and scripts
└── .env.example                    # Environment variables template
```

## 🚀 Quick Start

### Prerequisites

- Node.js 18+ (recommended: 20+) - **Required for Next.js 14**
- npm or yarn
- Supabase account (optional - app works with mock data)

> **Note**: If you get a Node.js version error, please upgrade to Node.js 18+ or use nvm: `nvm install 20 && nvm use 20`

### Installation

1. **Clone and install dependencies**:
   ```bash
   git clone <repository-url>
   cd montpro-app
   npm install
   ```

2. **Set up environment variables**:
   ```bash
   cp .env.example .env.local
   ```
   
   Edit `.env.local` with your Supabase credentials:
   ```env
   NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
   NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key-here
   ```

3. **Run the development server**:
   ```bash
   npm run dev
   ```

4. **Open your browser**:
   Navigate to [http://localhost:3000](http://localhost:3000)

## 📊 Database Schema (Optional)

If using Supabase, create these tables for full functionality:

### `metrics_daily`
```sql
CREATE TABLE metrics_daily (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  date date NOT NULL,
  kpi_key text NOT NULL,
  value numeric NOT NULL,
  change_pct numeric,
  created_at timestamp DEFAULT now()
);
```

### `ap_invoices` & `ar_invoices`
```sql
CREATE TABLE ap_invoices (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  type text NOT NULL CHECK (type IN ('payable', 'receivable')),
  reference text NOT NULL,
  company text NOT NULL,
  description text,
  amount numeric NOT NULL,
  invoice_date date NOT NULL,
  due_date date NOT NULL,
  days integer GENERATED ALWAYS AS (EXTRACT(DAY FROM (CURRENT_DATE - due_date))) STORED,
  status text NOT NULL CHECK (status IN ('unpaid', 'paid', 'overdue', 'partial')),
  created_at timestamp DEFAULT now(),
  updated_at timestamp DEFAULT now()
);

-- Create ar_invoices with same structure
CREATE TABLE ar_invoices (LIKE ap_invoices INCLUDING ALL);
```

### `aging_buckets`
```sql
CREATE TABLE aging_buckets (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  bucket_label text NOT NULL,
  amount numeric NOT NULL,
  count integer NOT NULL,
  kind text NOT NULL CHECK (kind IN ('AP', 'AR'))
);
```

### `cashflow_points`
```sql
CREATE TABLE cashflow_points (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  date date NOT NULL,
  inflow numeric NOT NULL,
  outflow numeric NOT NULL,
  net numeric GENERATED ALWAYS AS (inflow - outflow) STORED
);
```

## 🎨 Styling & Design

The application maintains **100% visual parity** with the original HTML dashboard:

- **Color Scheme**: Slate grays with amber accents (#fbbf24)
- **Typography**: Inter font family with multiple weights
- **Layout**: Fixed sidebar (280px) with collapsible functionality
- **Responsive**: Breakpoints at 768px, 1024px, 1400px
- **Animations**: Smooth transitions and hover effects
- **Icons**: Font Awesome 6.0 with consistent sizing

## 🤖 AI Assistant Features

The integrated chat assistant can help with:

- Cash flow trend analysis
- Overdue invoice identification
- Financial report generation
- Revenue and expense forecasting
- Custom data queries

**Example queries**:
- "Show me overdue invoices"
- "Analyze cash flow trends"
- "Generate AP/AR report"
- "Forecast next month"

## 📈 Component Features

### MetricCard
- Displays financial KPIs with change indicators
- Color-coded icons (cash, AR, revenue, health)
- Hover animations and responsive design

### FinancialTable
- Sortable columns with sticky headers
- Action buttons (edit, delete) with tooltips
- Status badges for invoice states
- Responsive horizontal scrolling

### CashflowForecast
- Interactive Chart.js line charts
- Time range selection (7d, 30d, 90d, custom)
- Currency switching (USD/EUR)
- Real-time metrics calculation

### APARTabs
- Seamless switching between AP and AR views
- Integrated aging analysis
- Export and filtering capabilities

## 🔧 Development

### Available Scripts

```bash
npm run dev        # Start development server
npm run build      # Build for production
npm run start      # Start production server
npm run lint       # Run ESLint
npm run typecheck  # Run TypeScript checks
```

### Code Quality

- **TypeScript**: Strict mode enabled
- **ESLint**: Next.js recommended rules
- **Type Safety**: Zod validation for all data
- **Error Handling**: Graceful fallbacks to mock data

## 🚀 Production Deployment

### Vercel (Recommended)

1. Connect your repository to Vercel
2. Add environment variables in Vercel dashboard
3. Deploy automatically on git push

### Docker

```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
RUN npm run build
EXPOSE 3000
CMD ["npm", "start"]
```

### Environment Variables

Required for production:
```env
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_key
```

## 🔄 Migration Details

This application was migrated from a static HTML dashboard with the following improvements:

✅ **Complete Feature Parity**: All original functionality preserved  
✅ **Modern Architecture**: Next.js 14 App Router with TypeScript  
✅ **Database Integration**: Supabase with real-time capabilities  
✅ **Component Architecture**: Reusable, maintainable components  
✅ **Type Safety**: Full TypeScript coverage with Zod validation  
✅ **Performance**: Optimized loading and responsive design  
✅ **Accessibility**: Proper ARIA labels and keyboard navigation  
✅ **SEO Ready**: Meta tags and structured data  

## 📝 License

This project is proprietary software. All rights reserved.

## 🤝 Contributing

Please follow the established patterns:

1. Use TypeScript for all new code
2. Follow the existing component structure
3. Maintain visual consistency with design system
4. Add proper error handling and loading states
5. Include mock data fallbacks for development

## 📞 Support

For questions or issues:
- Check the component documentation
- Review the mock data generators in `src/lib/db/types.ts`
- Ensure environment variables are properly configured
- Verify Supabase connection status

---

**Built with ❤️ using Next.js 14 and TypeScript**