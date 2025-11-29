# 📋 Deployment Checklist

Use this checklist when deploying your quiz app to production.

## ✅ Pre-Deployment Checklist

### 1. Database Preparation
- [ ] Backup development database
- [ ] Create production database
- [ ] Set strong database password
- [ ] Configure database firewall rules
- [ ] Set up automated backups
- [ ] Test database connection from production server

### 2. Backend Configuration
- [ ] Update `.env` for production
  - [ ] Set `NODE_ENV=production`
  - [ ] Change `JWT_SECRET` to strong random string
  - [ ] Update `DB_HOST`, `DB_USER`, `DB_PASSWORD`
  - [ ] Update `FRONTEND_URL` to production domain
  - [ ] Set `API_RATE_LIMIT` appropriately
- [ ] Remove `.env` from version control
- [ ] Test backend locally with production config
- [ ] Set up SSL certificates
- [ ] Configure domain and DNS

### 3. Frontend Configuration
- [ ] Update `apiBaseUrl` in `lib/config/app_config.dart`
- [ ] Generate unique `app_id` UUID for production
- [ ] Update `appName` and `packageName`
- [ ] Configure Google/Facebook OAuth credentials
- [ ] Set up Firebase project (if using)
- [ ] Update app icons and splash screen
- [ ] Configure Android signing keys
- [ ] Update version number

### 4. Content
- [ ] Add production questions (100+ minimum)
- [ ] Create relevant categories
- [ ] Add question explanations
- [ ] Test all quiz modes
- [ ] Verify answer verification logic
- [ ] Check question difficulty balance

### 5. Security
- [ ] Change all default passwords
- [ ] Generate strong JWT secret (32+ characters)
- [ ] Enable HTTPS/SSL
- [ ] Configure CORS for production domain only
- [ ] Review rate limiting settings
- [ ] Enable security headers (helmet)
- [ ] Set up firewall rules
- [ ] Disable debug mode in Flutter
- [ ] Remove console.log statements

### 6. Legal & Compliance
- [ ] Create Privacy Policy
- [ ] Create Terms of Service
- [ ] Add GDPR compliance (if targeting EU)
- [ ] Add Cookie Policy (for web)
- [ ] Create data deletion procedure
- [ ] Add contact/support information

### 7. Testing
- [ ] Test registration flow
- [ ] Test login/logout
- [ ] Test all quiz modes
- [ ] Test coin earning
- [ ] Test level progression
- [ ] Test leaderboard
- [ ] Test on multiple devices
- [ ] Test on different screen sizes
- [ ] Load testing (simulate users)
- [ ] Security testing

### 8. Monitoring & Analytics
- [ ] Set up error tracking (Sentry, Rollbar)
- [ ] Configure analytics (Firebase, Mixpanel)
- [ ] Set up server monitoring (uptime, CPU, memory)
- [ ] Configure database monitoring
- [ ] Set up log aggregation
- [ ] Create alerting rules
- [ ] Set up performance monitoring

### 9. Backup & Recovery
- [ ] Configure automated database backups
- [ ] Test backup restoration
- [ ] Document recovery procedures
- [ ] Set up offsite backup storage
- [ ] Create disaster recovery plan

### 10. Documentation
- [ ] Update API documentation
- [ ] Create admin user guide
- [ ] Document deployment process
- [ ] Create troubleshooting guide
- [ ] Document environment variables
- [ ] Create runbook for common issues

## 🚀 Deployment Steps

### Backend Deployment

#### Option A: VPS (DigitalOcean, Linode, Hostinger)

```bash
# 1. SSH into server
ssh user@your-server-ip

# 2. Install dependencies
sudo apt update
sudo apt install -y nodejs npm postgresql nginx

# 3. Clone repository
git clone your-repo-url /var/www/quiz-backend
cd /var/www/quiz-backend/quiz_backend

# 4. Install Node modules
npm install --production

# 5. Configure .env
nano .env
# (Set production values)

# 6. Set up PM2 for process management
npm install -g pm2
pm2 start src/server.js --name quiz-backend
pm2 startup
pm2 save

# 7. Configure Nginx as reverse proxy
sudo nano /etc/nginx/sites-available/quiz-backend
# (Add configuration - see below)
sudo ln -s /etc/nginx/sites-available/quiz-backend /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx

# 8. Set up SSL with Let's Encrypt
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d api.yourdomain.com
```

**Nginx Configuration:**
```nginx
server {
    listen 80;
    server_name api.yourdomain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

#### Option B: Docker

```bash
# 1. Create Dockerfile in quiz_backend/
cat > Dockerfile << EOF
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install --production
COPY . .
EXPOSE 3000
CMD ["node", "src/server.js"]
EOF

# 2. Build image
docker build -t quiz-backend .

# 3. Run container
docker run -d \
  --name quiz-backend \
  -p 3000:3000 \
  --env-file .env \
  --restart unless-stopped \
  quiz-backend
```

#### Option C: Cloud Platform (AWS, GCP, Azure)

See cloud provider documentation for:
- EC2/Compute Engine/VM deployment
- Elastic Beanstalk/App Engine
- Load balancing
- Auto-scaling

### Frontend Deployment

#### Web App

```bash
# 1. Build for production
cd /workspace/quiz_app
flutter build web --release

# 2. Deploy to hosting
# Option A: Firebase Hosting
firebase init
firebase deploy

# Option B: Netlify
netlify deploy --prod --dir=build/web

# Option C: Vercel
vercel --prod

# Option D: VPS/Nginx
scp -r build/web/* user@server:/var/www/quiz-app/
# Configure nginx to serve static files
```

#### Android App

```bash
# 1. Build APK
flutter build apk --release

# 2. Build App Bundle (for Play Store)
flutter build appbundle --release

# 3. Sign APK (if not auto-signed)
# See: https://docs.flutter.dev/deployment/android

# 4. Test on device
flutter install

# 5. Upload to Play Store
# - Go to Google Play Console
# - Create app listing
# - Upload AAB file
# - Fill in store listing
# - Submit for review
```

#### iOS App (if needed)

```bash
# 1. Build for iOS
flutter build ios --release

# 2. Open in Xcode
open ios/Runner.xcworkspace

# 3. Archive and upload to App Store
# Follow Xcode instructions
```

## 📊 Post-Deployment Checklist

### Immediate (Day 1)
- [ ] Verify app is accessible
- [ ] Test registration and login
- [ ] Monitor server logs
- [ ] Check database connections
- [ ] Test API endpoints
- [ ] Verify SSL/HTTPS
- [ ] Check error tracking
- [ ] Monitor performance

### Week 1
- [ ] Review analytics data
- [ ] Check error rates
- [ ] Monitor user feedback
- [ ] Review server performance
- [ ] Check database performance
- [ ] Optimize slow queries
- [ ] Fix critical bugs
- [ ] Update documentation

### Month 1
- [ ] Analyze user retention
- [ ] Review engagement metrics
- [ ] Plan feature updates
- [ ] Optimize costs
- [ ] Scale if needed
- [ ] A/B test changes
- [ ] Gather user feedback
- [ ] Plan marketing strategy

## 🔧 Production Environment Variables

```env
# .env for production
NODE_ENV=production
PORT=3000

# Database (Production)
DB_HOST=your-db-server.com
DB_PORT=5432
DB_NAME=quiz_app_prod
DB_USER=quiz_prod_user
DB_PASSWORD=STRONG_RANDOM_PASSWORD_HERE

# JWT (MUST CHANGE)
JWT_SECRET=GENERATE_STRONG_RANDOM_32_CHAR_STRING
JWT_EXPIRES_IN=7d

# OAuth (Get from provider consoles)
GOOGLE_CLIENT_ID=your-production-google-id
GOOGLE_CLIENT_SECRET=your-production-google-secret
FACEBOOK_APP_ID=your-production-facebook-id
FACEBOOK_APP_SECRET=your-production-facebook-secret

# Frontend (Your production domain)
FRONTEND_URL=https://quizmaster.com

# Security
API_RATE_LIMIT=100
```

## 🚨 Emergency Procedures

### Backend Down
```bash
# 1. Check if process is running
pm2 list

# 2. Check logs
pm2 logs quiz-backend

# 3. Restart if needed
pm2 restart quiz-backend

# 4. Check database
psql -U quiz_user -d quiz_app_db -c "SELECT 1"
```

### Database Issues
```bash
# 1. Check connections
psql -U quiz_user -d quiz_app_db

# 2. Check active connections
SELECT * FROM pg_stat_activity;

# 3. Restore from backup if needed
pg_restore -U quiz_user -d quiz_app_db backup.dump
```

### High Load
```bash
# 1. Check server resources
htop
df -h

# 2. Check database performance
# Run EXPLAIN ANALYZE on slow queries

# 3. Scale horizontally if needed
# Add more server instances behind load balancer
```

## 📈 Scaling Checklist

### When to Scale
- [ ] Response time > 1 second
- [ ] CPU usage > 80% consistently
- [ ] Memory usage > 90%
- [ ] Database connections maxed out
- [ ] User complaints about speed
- [ ] Planning for 10x user growth

### Scaling Options
- [ ] Vertical scaling (bigger server)
- [ ] Horizontal scaling (more servers)
- [ ] Database read replicas
- [ ] Redis caching layer
- [ ] CDN for static assets
- [ ] Load balancer
- [ ] Separate database server
- [ ] Microservices architecture

## ✅ Launch Day Checklist

**Morning:**
- [ ] Final backup of database
- [ ] Deploy backend to production
- [ ] Deploy frontend to production
- [ ] Test all critical flows
- [ ] Monitor error logs

**During Launch:**
- [ ] Announce on social media
- [ ] Monitor server metrics
- [ ] Watch error tracking
- [ ] Respond to user feedback
- [ ] Be ready to rollback

**Evening:**
- [ ] Review analytics
- [ ] Check for critical bugs
- [ ] Prepare hotfix if needed
- [ ] Update team on metrics
- [ ] Plan next day priorities

## 🎉 Success Metrics

Track these KPIs:
- **DAU/MAU**: Daily/Monthly Active Users
- **Retention**: Day 1, 7, 30 retention rates
- **Engagement**: Sessions per user, time in app
- **Monetization**: ARPU, conversion rates
- **Technical**: Response time, error rate, uptime

## 📞 Support

- Backend logs: `pm2 logs quiz-backend`
- Database logs: `/var/log/postgresql/`
- Nginx logs: `/var/log/nginx/`
- Application logs: Check your log aggregation service

---

**Remember**: Take it one step at a time. Test thoroughly. Deploy with confidence! 🚀
