/**
 * Extract app_id from request headers or body
 */
export const extractAppId = (req, res, next) => {
  // Try to get app_id from header first, then from body
  const appId = req.headers['x-app-id'] || req.body.app_id || req.query.app_id;
  
  if (!appId) {
    return res.status(400).json({
      success: false,
      message: 'app_id is required. Provide it in X-App-ID header or request body.'
    });
  }
  
  req.appId = appId;
  next();
};

/**
 * Validate UUID format
 */
export const validateUUID = (uuid) => {
  const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
  return uuidRegex.test(uuid);
};

export default {
  extractAppId,
  validateUUID
};
