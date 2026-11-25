const jwt = require('jsonwebtoken');

// Check if the user is authenticated and get the user id from the JWT token
function authenticateToken(req, res, next) {
    const authHeader = req.headers['authorization'];
    if(!authHeader || !authHeader.startsWith('Bearer ')) {
        return res.status(401).json({ message: 'Unauthorized' });
    }
    const token = authHeader && authHeader.split(' ')[1];
    if (token == null) return res.status(401).json({ message: 'missing token' });

    try {
        // get the user id from the JWT token
        const decoded = jwt.verify(token, process.env.JWT_SECRET || 'default_secret');
        const { id, mode } = decoded;
        req.userId = id;
        req.mode = mode;
        next();
    }
    catch (err) {
        return res.status(403).json({ message: 'Forbidden' });
    }
}

function authenticateMode(req,res,next) {
    if (req.mode !== 'parental') {
        return res.status(403).json({ message: 'Forbidden' });
    }
    next();
}

module.exports = { authenticateToken, authenticateMode };