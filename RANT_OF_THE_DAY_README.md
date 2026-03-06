# Rant of the Day Algorithm - GoRant

## Overview

The "Rant of the Day" is a featured rant selected daily based on a comprehensive scoring algorithm that considers multiple engagement factors. This feature highlights the most impactful and community-supported rants from the previous 24 hours.

## Algorithm Components

### Scoring Factors (Weighted)

1. **Direct Reactions on Rant (40% weight)**
   - Supportive reactions: 3 points each
   - Helpful reactions: 2 points each
   - Funny reactions: 1 point each
   - Inspiring reactions: 1 point each

2. **Comment Quality (40% weight)**
   - Base points for each comment (2 points)
   - Average reaction quality on comments (weighted by positivity)
   - Positive engagement ratio (comments with supportive/helpful reactions)

3. **Engagement Level (20% weight)**
   - Total reaction count
   - Comment count (capped at 10 for fairness)
   - Discussion bonus (when both reactions and comments exist)

4. **Recency Multiplier**
   - Posts in first 12 hours: full score
   - Gradual decay over 48 hours (minimum 50% multiplier)

### Final Score Formula
```
Final Score = (Reaction Score × 0.4 + Comment Quality Score × 0.4 + Engagement Score × 0.2) × Recency Multiplier
```

## Selection Process

### Daily Selection
- Runs automatically every day at midnight
- Considers only rants from the previous 24 hours
- Excludes already selected "rants of the day"
- Selects the highest-scoring eligible rant

### Manual Updates
- Admin endpoint available for manual selection
- Previous day's selection is unmarked
- New selection is logged in audit trail

## API Endpoints

### Public Endpoints

#### Get Current Rant of the Day
```http
GET /api/daily
```
Returns today's selected rant of the day with full details.

#### Get Rant of the Day History
```http
GET /api/daily/history?limit=30
```
Returns past rant of the day selections.

#### Check if Rant is Rant of the Day
```http
GET /api/daily/check/:rantId
```
Returns whether a specific rant is currently the rant of the day.

### Analysis Endpoints

#### Get Top Rants (Last 24 Hours)
```http
GET /api/daily/top?limit=10
```
Returns ranked list of top-scoring rants from the last 24 hours.

#### Get Rant Scoring Analysis
```http
GET /api/daily/analysis/:rantId
```
Returns detailed scoring breakdown for a specific rant.

#### Preview Potential Rant of the Day
```http
GET /api/daily/preview
```
Returns the current top-scoring rant (what would be selected next).

### Admin Endpoints

#### Update Rant of the Day
```http
POST /api/daily/update
```
Manually trigger rant of the day selection.

#### Run Daily Selection
```http
POST /api/daily/run-daily
```
Execute the complete daily selection process.

## Database Implementation

### Core Functions

#### `calculate_rant_score(rant_id)`
Calculates comprehensive score for a single rant using all algorithm factors.

#### `get_rant_of_the_day()`
Returns the top-scoring rant from the last 24 hours.

#### `update_rant_of_the_day()`
Updates the rant of the day selection and logs the change.

#### `get_current_rant_of_the_day()`
Returns today's currently selected rant of the day.

### Utility Functions

#### `get_top_rants_last_24h(limit)`
Returns ranked list of top rants for analysis.

#### `run_daily_rant_selection()`
Complete daily selection process with logging.

## Usage Examples

### Frontend Integration

```typescript
// Get today's rant of the day
const response = await fetch('/api/daily');
const { data: rantOfTheDay } = await response.json();

// Check if a rant is featured
const isFeatured = await fetch(`/api/daily/check/${rantId}`);

// Get scoring analysis for debugging
const analysis = await fetch(`/api/daily/analysis/${rantId}`);
```

### Backend Service Usage

```typescript
import { RantOfTheDayService } from './services/rantOfTheDayService';

// Get current rant of the day
const rantOfTheDay = await RantOfTheDayService.getCurrentRantOfTheDay();

// Calculate score for a rant
const score = await RantOfTheDayService.calculateRantScore(rantId);

// Update selection manually
await RantOfTheDayService.updateRantOfTheDay();
```

### Cron Job Setup

```bash
# Run daily at midnight
0 0 * * * curl -X POST http://your-api.com/api/daily/run-daily
```

Or in Node.js with `node-cron`:

```typescript
import cron from 'node-cron';
import { RantOfTheDayService } from './services/rantOfTheDayService';

// Run daily at midnight
cron.schedule('0 0 * * *', async () => {
  try {
    await RantOfTheDayService.runDailyRantSelection();
    console.log('Daily rant selection completed');
  } catch (error) {
    console.error('Daily rant selection failed:', error);
  }
});
```

## Algorithm Tuning

### Adjusting Weights
The algorithm weights can be adjusted by modifying the `calculate_rant_score` function:

```sql
-- Current weights: reactions 0.4, comments 0.4, engagement 0.2
final_score := (
    (reaction_score * 0.4) +
    (comment_quality_score * 0.4) +
    (engagement_score * 0.2)
) * recency_multiplier;
```

### Reaction Point Values
Modify the point values assigned to different reaction types:

```sql
-- Current: supportive=3, helpful=2, funny=1, inspiring=1
reaction_score := (
    (supportive_reactions * 3.0) +
    (helpful_reactions * 2.0) +
    (funny_reactions * 1.0) +
    (inspiring_reactions * 1.0)
);
```

### Recency Decay
Adjust how quickly scores decay over time:

```sql
-- Current: 50% minimum, decays over 48 hours
recency_multiplier := GREATEST(0.5, 1.0 - (hours_since_post / 48.0));
```

## Monitoring and Analytics

### Key Metrics to Track
- Daily selection participation rate
- Average scores over time
- Reaction type distribution
- Comment engagement rates
- User satisfaction with selections

### Performance Considerations
- Scoring calculations are cached in the database
- Indexes optimize query performance
- Background jobs handle statistic updates
- API endpoints include appropriate rate limiting

## Future Enhancements

### Potential Improvements
- Machine learning-based sentiment analysis for comments
- User preference learning for personalized selections
- Time-of-day optimization for different audiences
- A/B testing different scoring algorithms
- Community voting integration

### Additional Features
- Weekly/Monthly highlights
- Category-based daily rants (e.g., "Funniest Rant")
- Seasonal algorithm adjustments
- User feedback integration
- Social media sharing optimization