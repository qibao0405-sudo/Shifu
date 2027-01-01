// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20, SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IERC20Metadata} from "@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

/// One asset per packet. No administrative withdrawal, upgrade or arbitrary call.
/// Only standard fixed-balance, exact-transfer tokens are supported.
contract ShifuV4 is ReentrancyGuard {
    using SafeERC20 for IERC20;

    struct Packet {
        address sender;
        uint64 expiresAt;
        uint32 remainingShares;
        uint256 remainingAmount;
        bool friendsOnly;
    }
    struct Asset { address token; uint8 decimals; }

    address public organizer;
    uint256 public lastId;
    mapping(uint256 => Packet) public packets;
    mapping(uint256 => Asset) public packetAsset;
    mapping(uint256 => mapping(address => bool)) public invited;
    mapping(uint256 => mapping(address => bool)) public hasClaimed;

    event PacketCreated(uint256 indexed id, address indexed sender, uint256 amount, uint32 shares, uint64 expiresAt, bool friendsOnly);
    event TokenFunded(uint256 indexed id, address indexed token, uint8 decimals, uint256 amount);
    event Claimed(uint256 indexed id, address indexed receiver, uint256 amount);
    event Refunded(uint256 indexed id, address indexed sender, uint256 amount);

    error InvalidShares();
    error InvalidDuration();
    error InvalidRecipient();
    error InvalidToken();
    error InexactTransfer();
    error TransferFailed();
    error UnknownPacket();
    error Expired();
    error NotInvited();
    error AlreadyClaimed();
    error EmptyPacket();
    error NotExpired();
    error NotSender();
    error InvalidRequest();

    constructor() {
        if (block.chainid != 56) revert InvalidRequest();
        organizer = msg.sender;
    }

    function createPacket(uint32 shares, uint32 durationSeconds) external payable nonReentrant returns (uint256) {
        return _create(msg.value, shares, durationSeconds, false);
    }

    function createFor(address[] calldata friends, uint32 durationSeconds) external payable nonReentrant returns (uint256) {
        return _friends(msg.value, friends, durationSeconds, address(0));
    }

    function createTokenPacket(address token, uint8 decimals, uint256 amount, uint32 shares, uint32 durationSeconds)
        external nonReentrant returns (uint256 id)
    {
        id = _create(amount, shares, durationSeconds, false);
        _fund(id, token, decimals, amount);
    }

    function createTokenFor(address token, uint8 decimals, uint256 amount, address[] calldata friends, uint32 durationSeconds)
        external nonReentrant returns (uint256 id)
    {
        id = _friends(amount, friends, durationSeconds, token);
        _fund(id, token, decimals, amount);
    }

    function _friends(uint256 amount, address[] calldata friends, uint32 duration, address token) private returns (uint256 id) {
        if (friends.length > 30) revert InvalidShares();
        id = _create(amount, uint32(friends.length), duration, true);
        for (uint256 i; i < friends.length; ++i) {
            address who = friends[i];
            if (who == address(0) || who == address(this) || who == token || invited[id][who]) revert InvalidRecipient();
            invited[id][who] = true;
        }
    }

    function _create(uint256 amount, uint32 shares, uint32 duration, bool restricted) private returns (uint256 id) {
        if (shares == 0 || amount < shares) revert InvalidShares();
        if (duration < 10 minutes || duration > 3 days) revert InvalidDuration();
        uint64 expiry = uint64(block.timestamp + duration);
        id = ++lastId;
        packets[id] = Packet(msg.sender, expiry, shares, amount, restricted);
        emit PacketCreated(id, msg.sender, amount, shares, expiry, restricted);
    }

    function _fund(uint256 id, address token, uint8 decimals, uint256 amount) private {
        if (token.code.length == 0 || token == address(this) || decimals > 36 || IERC20Metadata(token).decimals() != decimals) {
            revert InvalidToken();
        }
        packetAsset[id] = Asset(token, decimals);
        _move(IERC20(token), msg.sender, address(this), amount);
        emit TokenFunded(id, token, decimals, amount);
    }

    // A deposit always comes from the caller. Reject fees on either side of
    // either transfer rather than charging them to the other packets.
    function _move(IERC20 asset, address from, address to, uint256 amount) private {
        uint256 beforeFrom = asset.balanceOf(from);
        uint256 beforeTo = asset.balanceOf(to);
        if (from == address(this)) asset.safeTransfer(to, amount);
        else asset.safeTransferFrom(from, to, amount);
        if (beforeFrom < amount || asset.balanceOf(from) != beforeFrom - amount || asset.balanceOf(to) != beforeTo + amount) {
            revert InexactTransfer();
        }
    }

    function claim(uint256 id) external nonReentrant { _claim(id, msg.sender); }
    function refund(uint256 id) external nonReentrant { _refund(id, msg.sender); }

    function _claim(uint256 id, address who) private {
        Packet storage p = packets[id];
        if (p.sender == address(0)) revert UnknownPacket();
        if (block.timestamp >= p.expiresAt) revert Expired();
        if (p.friendsOnly && !invited[id][who]) revert NotInvited();
        if (hasClaimed[id][who]) revert AlreadyClaimed();
        if (p.remainingShares == 0) revert EmptyPacket();
        uint256 amount = p.remainingAmount / p.remainingShares;
        hasClaimed[id][who] = true;
        p.remainingAmount -= amount;
        --p.remainingShares;
        emit Claimed(id, who, amount);
        _pay(id, who, amount);
    }

    function _refund(uint256 id, address who) private {
        Packet storage p = packets[id];
        if (p.sender == address(0)) revert UnknownPacket();
        if (p.sender != who) revert NotSender();
        if (block.timestamp < p.expiresAt) revert NotExpired();
        uint256 amount = p.remainingAmount;
        if (amount == 0) revert EmptyPacket();
        p.remainingAmount = 0;
        p.remainingShares = 0;
        emit Refunded(id, who, amount);
        _pay(id, who, amount);
    }

    function _pay(uint256 id, address who, uint256 amount) private {
        address token = packetAsset[id].token;
        if (token == address(0)) {
            (bool ok,) = payable(who).call{value: amount}("");
            if (!ok) revert TransferFailed();
        } else {
            _move(IERC20(token), address(this), who, amount);
        }
    }

    bytes32 private constant DOMAIN = keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");
    bytes32 private constant CLAIM = keccak256("Claim(uint256 packetId,address recipient,address payer,uint256 deadline)");
    bytes32 private constant REFUND = keccak256("Refund(uint256 packetId,address recipient,address payer,uint256 deadline)");

    function sponsoredClaim(uint256 id, address recipient, uint256 deadline, bytes calldata sig) external nonReentrant {
        _authorize(CLAIM, id, recipient, deadline, sig);
        _claim(id, recipient);
    }

    function sponsoredRefund(uint256 id, address recipient, uint256 deadline, bytes calldata sig) external nonReentrant {
        _authorize(REFUND, id, recipient, deadline, sig);
        _refund(id, recipient);
    }

    // A claim can be consumed once per (packet, recipient); a refund empties the packet.
    function _authorize(bytes32 action, uint256 id, address who, uint256 deadline, bytes calldata sig) private view {
        Packet storage p = packets[id];
        if (!p.friendsOnly || p.sender != organizer || block.timestamp > deadline || deadline > block.timestamp + 600) {
            revert InvalidRequest();
        }
        bytes32 domain = keccak256(abi.encode(DOMAIN, keccak256("Shifu"), keccak256("4"), block.chainid, address(this)));
        bytes32 payload = keccak256(abi.encode(action, id, who, msg.sender, deadline));
        if (ECDSA.recover(MessageHashUtils.toTypedDataHash(domain, payload), sig) != who) revert InvalidRequest();
    }
}
