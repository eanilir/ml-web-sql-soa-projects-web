// Minimal setup: disable external cache to avoid extra dependencies
const cacheMiddleware = () => (req, res, next) => next();
const setCacheData = async () => {};
const clearCache = async () => {};

module.exports = {
    cacheMiddleware,
    setCacheData,
    clearCache
};
