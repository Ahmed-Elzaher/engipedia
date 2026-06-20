const Student = require('../models/Student');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const sendEmail = require('../utils/sendEmail');

// @desc    Register user
// @route   POST /api/auth/register
// @access  Public
exports.register = async (req, res) => {
    try {
        const { name, email, password, department, academicYear, universityId } = req.body;

        // Create user
        const user = await Student.create({
            name,
            email,
            password,
            department,
            academicYear,
            universityId
        });

        sendTokenResponse(user, 200, res, req);
    } catch (err) {
        console.error(err);
        res.status(400).json({ success: false, error: err.message });
    }
};

// @desc    Login user
// @route   POST /api/auth/login
// @access  Public
exports.login = async (req, res) => {
    try {
        const { email, password } = req.body;

        // Validate email & password
        if (!email || !password) {
            return res.status(400).json({ success: false, error: 'Please provide an email and password' });
        }

        // Check for user
        const user = await Student.findOne({ email }).select('+password');

        if (!user) {
            return res.status(401).json({ success: false, error: 'Invalid credentials' });
        }

        // Check if password matches
        const isMatch = await user.matchPassword(password);

        if (!isMatch) {
            return res.status(401).json({ success: false, error: 'Invalid credentials' });
        }

        sendTokenResponse(user, 200, res, req);
    } catch (err) {
        console.error(err);
        res.status(400).json({ success: false, error: err.message });
    }
};

const sendTokenResponse = (user, statusCode, res, req) => {
    // Check if JWT_SECRET is configured
    if (!process.env.JWT_SECRET) {
        return res.status(500).json({
            success: false,
            error: 'JWT_SECRET is not defined in environment variables'
        });
    }

    // Create token
    const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET, {
        expiresIn: '30d',
    });


    const isProduction = process.env.NODE_ENV === 'production' || req.get('host').includes('railway') || req.get('host').includes('render') || req.get('host').includes('vercel');

    const options = {
        expires: new Date(
            Date.now() + 30 * 24 * 60 * 60 * 1000
        ),
        httpOnly: true,
        secure: true, // Modern browsers require secure for sameSite: 'none'
        sameSite: 'none'
    };

    // If on localhost without HTTPS, we might need lax (but Vercel requires none)
    if (req.get('host').includes('localhost')) {
        options.secure = false;
        options.sameSite = 'lax';
    }

    res
        .status(statusCode)
        .cookie('token', token, options)
        .json({
            success: true,
            token, // Also send token in response body for backup
            user: {
                id: user._id,
                name: user.name,
                email: user.email,
                role: user.role
            }
        });
};

// @desc    Forgot Password
// @route   POST /api/auth/forgotpassword
// @access  Public
exports.forgotPassword = async (req, res, next) => {
    const user = await Student.findOne({ email: req.body.email });

    if (!user) {
        return res.status(404).json({ success: false, error: 'There is no user with that email' });
    }

    // Get reset token
    const resetToken = user.getResetPasswordToken();

    await user.save({ validateBeforeSave: false });

    // Create reset url (kept for reference, but we send the token itself)
    const resetUrl = `${req.protocol}://${req.get('host')}/api/auth/resetpassword/${resetToken}`;

    const message = `You are receiving this email because you (or someone else) has requested the reset of a password. \n\nYour 4-digit password reset code is: ${resetToken}\n\nUse this code in the Engipedia app to reset your password.`;

    try {
        await sendEmail({
            email: user.email,
            subject: 'Password Reset Token',
            message,
        });

        res.status(200).json({ success: true, data: 'Email sent' });
    } catch (err) {
        console.log(err);
        user.resetPasswordToken = undefined;
        user.resetPasswordExpire = undefined;

        await user.save({ validateBeforeSave: false });

        return res.status(500).json({ success: false, error: 'Email could not be sent' });
    }
};

// @desc    Reset Password
// @route   PUT /api/auth/resetpassword/:resettoken
// @access  Public
exports.resetPassword = async (req, res, next) => {
    // Get hashed token
    const resetPasswordToken = crypto
        .createHash('sha256')
        .update(req.params.resettoken)
        .digest('hex');

    const user = await Student.findOne({
        resetPasswordToken,
        resetPasswordExpire: { $gt: Date.now() },
    });

    if (!user) {
        return res.status(400).json({ success: false, error: 'Invalid token' });
    }

    // Set new password
    user.password = req.body.password;
    user.resetPasswordToken = undefined;
    user.resetPasswordExpire = undefined;

    await user.save();

    sendTokenResponse(user, 200, res, req);
};

// @desc    Get current logged in user
// @route   GET /api/auth/me
// @access  Private
exports.getMe = async (req, res, next) => {
    // user is already available in req due to the protect middleware
    const user = await Student.findById(req.user.id);

    res.status(200).json({
        success: true,
        data: user,
    });
};

// @desc    Update user details
// @route   PUT /api/auth/updatedetails
// @access  Private
exports.updateDetails = async (req, res, next) => {
    const fieldsToUpdate = {
        name: req.body.name,
        email: req.body.email,
    };

    const user = await Student.findByIdAndUpdate(req.user.id, fieldsToUpdate, {
        new: true,
        runValidators: true,
    });

    res.status(200).json({
        success: true,
        data: user,
    });
};

// @desc    Update password
// @route   PUT /api/auth/updatepassword
// @access  Private
exports.updatePassword = async (req, res, next) => {
    const { currentPassword, newPassword } = req.body;

    if (!currentPassword || !newPassword) {
        return res.status(400).json({
            success: false,
            error: 'Please provide current and new password'
        });
    }

    const user = await Student.findById(req.user.id).select('+password');

    // Check current password
    if (!(await user.matchPassword(currentPassword))) {
        return res.status(401).json({
            success: false,
            error: 'Incorrect current password'
        });
    }

    user.password = newPassword;
    await user.save();

    sendTokenResponse(user, 200, res, req);
};

// @desc    Log user out / clear cookie
// @route   GET /api/auth/logout
// @access  Private
exports.logout = async (req, res, next) => {
    const options = {
        expires: new Date(0),
        httpOnly: true,
        secure: true,
        sameSite: 'none'
    };

    if (req.get('host').includes('localhost')) {
        options.secure = false;
        options.sameSite = 'lax';
    }

    res.cookie('token', '', options);

    res.status(200).json({
        success: true,
        data: {},
    });
};
