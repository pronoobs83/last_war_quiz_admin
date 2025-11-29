# 📢 AD NETWORK COMPARISON FOR QUIZ APPS

## Why Not AdMob/AdSense?

You mentioned wanting alternatives. Here's why people choose alternatives:
- AdMob has strict policies (risk of account ban)
- High payment threshold ($100)
- Limited for gaming apps
- Better alternatives exist for quiz/gaming apps

---

## 🏆 TOP RECOMMENDATION: Unity Ads

### Why Unity Ads is Best for Quiz Apps

| Aspect | Rating | Notes |
|--------|--------|-------|
| **Android Support** | ⭐⭐⭐⭐⭐ | Excellent SDK |
| **Web Support** | ⭐⭐⭐⭐ | Good web SDK |
| **Gaming Focus** | ⭐⭐⭐⭐⭐ | Made for games |
| **Rewarded Video** | ⭐⭐⭐⭐⭐ | Best implementation |
| **Fill Rate** | ⭐⭐⭐⭐ | 85-95% globally |
| **CPM Rates** | ⭐⭐⭐⭐ | $5-15 rewarded |
| **Payment Threshold** | ⭐⭐⭐⭐⭐ | Only $25 |
| **Ease of Setup** | ⭐⭐⭐⭐ | Straightforward |

### Unity Ads Revenue Estimates

| Ad Type | Web CPM | Android CPM |
|---------|---------|-------------|
| Rewarded Video | $3-8 | $5-15 |
| Interstitial | $2-5 | $3-8 |
| Banner | $0.50-2 | $1-3 |

### Integration Code Example

```javascript
// Web Integration
import { UnityAds } from 'react-unity-ads';

const showRewardedAd = async () => {
  const result = await UnityAds.show('rewardedVideo');
  if (result === 'completed') {
    // Give user reward (coins, life, etc.)
    addCoins(50);
  }
};
```

---

## 📊 FULL AD NETWORK COMPARISON

### Tier 1: Best for Quiz/Gaming Apps

| Network | Android | Web | Min Payout | Best For |
|---------|---------|-----|------------|----------|
| **Unity Ads** | ✅ | ✅ | $25 | Quiz/Gaming |
| **AppLovin** | ✅ | ✅ | $20 | High eCPM |
| **ironSource** | ✅ | ✅ | $100 | Mediation |
| **Vungle** | ✅ | ✅ | $50 | Video ads |

### Tier 2: Good Alternatives

| Network | Android | Web | Min Payout | Best For |
|---------|---------|-----|------------|----------|
| **Meta Audience** | ✅ | ✅ | $100 | Social users |
| **InMobi** | ✅ | ✅ | $50 | Asia traffic |
| **Start.io** | ✅ | ✅ | $50 | Easy setup |
| **Pangle** | ✅ | ✅ | $100 | TikTok users |
| **Chartboost** | ✅ | ❌ | $100 | Gaming |

### Tier 3: Web-Only Options

| Network | Best For | Min Payout |
|---------|----------|------------|
| **Ezoic** | Content sites | $20 |
| **Mediavine** | High traffic | $25 |
| **PropellerAds** | Pop-under | $5 |
| **AdsTerra** | Global reach | $5 |

---

## 💡 RECOMMENDED STRATEGY

### For Your Project: Use Mediation

Mediation means using multiple ad networks and showing the highest-paying ad:

```
┌─────────────────────────────────────────────┐
│           AD MEDIATION SETUP                │
├─────────────────────────────────────────────┤
│                                             │
│   App requests ad                           │
│         │                                   │
│         ▼                                   │
│   ┌─────────────┐                          │
│   │  AppLovin   │  ◄── Mediation Platform  │
│   │    MAX      │                          │
│   └─────┬───────┘                          │
│         │                                   │
│         ▼ Checks which network pays most   │
│   ┌─────────────────────────────────┐      │
│   │ Unity │ Meta │ Pangle │ Vungle │      │
│   │  $8   │  $6  │   $5   │   $7   │      │
│   └───┬───┴──────┴────────┴────────┘      │
│       │                                    │
│       ▼ Shows Unity ad ($8 CPM)           │
│   ┌─────────────┐                          │
│   │   USER      │                          │
│   │   SEES AD   │                          │
│   └─────────────┘                          │
│                                             │
│   Result: You always get best rate!        │
└─────────────────────────────────────────────┘
```

### Simple Setup (Phase 1)
Just use Unity Ads alone:
- Easier to implement
- Good rates
- Works on web + Android

### Advanced Setup (Phase 2)
Add AppLovin MAX mediation:
- Higher overall revenue (20-40% more)
- More complex setup
- Multiple SDK integrations

---

## 📱 PLATFORM-SPECIFIC RECOMMENDATIONS

### For Android App

**Primary:** Unity Ads
**Why:** 
- Best SDK for games
- Rewarded videos work great
- Good fill rates globally

**Setup Steps:**
1. Create Unity Ads account
2. Add game in dashboard
3. Create ad placements (rewarded, interstitial)
4. Get Game ID and Placement IDs
5. Add SDK to React Native app

### For Web App

**Primary:** Unity Ads Web SDK
**Why:**
- Same dashboard as Android
- Consistent implementation
- Single reporting

**Alternative if Unity web doesn't work well:**
- Use PropellerAds or AdsTerra for web
- Different networks for web vs mobile is OK

---

## 💰 REVENUE OPTIMIZATION TIPS

### 1. Prioritize Rewarded Video
```
Revenue breakdown for quiz apps:
- Rewarded Video: 60-70% of ad revenue
- Interstitial: 25-35%
- Banner: 5-10%
```

### 2. Optimal Ad Frequency
```
Quiz App Best Practices:
- Rewarded: Unlimited (user-initiated)
- Interstitial: Every 3-4 quiz completions
- Banner: Show on non-gameplay screens
```

### 3. User-Friendly Ad Triggers
```
✅ DO:
- "Watch ad for extra life"
- "Double your coins?"
- "Continue playing?"

❌ DON'T:
- Force ads every question
- Interrupt gameplay
- No option to skip
```

### 4. Regional Optimization
```
High CPM countries: USA, UK, Canada, Australia
Medium CPM: Europe, Japan, Korea
Lower CPM: India, Brazil, Southeast Asia

Tip: Show more ads to high-CPM users
```

---

## 🔧 IMPLEMENTATION CHECKLIST

### Unity Ads Setup

- [ ] Create Unity account
- [ ] Create organization
- [ ] Add new project (game)
- [ ] Create ad placements:
  - [ ] rewarded_video (for extra life, double coins)
  - [ ] interstitial (between games)
  - [ ] banner (optional)
- [ ] Get credentials:
  - [ ] Game ID (numbers)
  - [ ] Placement IDs
- [ ] Enable test mode for development
- [ ] Add to app:
  - [ ] Web: npm install react-unity-webgl
  - [ ] Android: expo install react-native-unity-ads

### Ad Placement Strategy

| Trigger | Ad Type | Reward |
|---------|---------|--------|
| Out of lives | Rewarded | +1 life |
| Quiz complete | Rewarded | 2x coins |
| Want to continue | Rewarded | Continue quiz |
| Every 3 quizzes | Interstitial | None |
| Home screen | Banner | None |
| Leaderboard | Banner | None |

---

## 📈 EXPECTED EARNINGS

### Conservative Estimate (Unity Ads Only)

| DAU | Ad Views/Day | Monthly Revenue |
|-----|--------------|-----------------|
| 100 | 300 | $15-30 |
| 500 | 1,500 | $75-150 |
| 1,000 | 3,000 | $150-300 |
| 5,000 | 15,000 | $750-1,500 |
| 10,000 | 30,000 | $1,500-3,000 |

*Assumes 3 ad views per user per day, $5 average CPM*

### With Mediation (+30-40%)

| DAU | Unity Only | With Mediation |
|-----|------------|----------------|
| 1,000 | $225 | $290-315 |
| 5,000 | $1,125 | $1,460-1,575 |
| 10,000 | $2,250 | $2,925-3,150 |

---

## ⚠️ IMPORTANT NOTES

### Policy Compliance
- Don't incentivize clicks
- Don't auto-play ads
- Provide skip option for interstitials
- Clear "Ad" labels
- GDPR consent for EU users
- COPPA compliance if kids use app

### Payment Info
- Unity: Payoneer, PayPal, Bank transfer
- AppLovin: PayPal, Bank transfer
- Most networks: NET 30 (paid monthly)

### Testing
- Always use test mode during development
- Test on real devices before launch
- Monitor fill rates in production
- A/B test ad placements

---

## 🎯 FINAL RECOMMENDATION

**Start Simple, Scale Up:**

1. **Month 1-3:** Unity Ads only
   - Focus on building great app
   - Learn ad optimization
   
2. **Month 4-6:** Add AppLovin MAX
   - Integrate mediation
   - Add 2-3 more networks
   
3. **Month 6+:** Optimize
   - A/B test placements
   - Segment by region
   - Maximize eCPM

---

**Unity Ads is your best starting point. Easy to set up, works on both platforms, and good revenue for quiz/gaming apps!**
