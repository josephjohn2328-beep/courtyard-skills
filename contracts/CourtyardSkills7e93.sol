// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Context} from "@openzeppelin/contracts/utils/Context.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {GoodBuildContext} from "./goodbuild/GoodBuildContext.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

error AlreadySetUp();
error NotForThisWallet();
error CheckTheDetails();
error NotOpenRightNow();
error AlreadyDone();
error NothingToCollect();

abstract contract StudioApp is ReentrancyGuard, GoodBuildContext {
    using SafeERC20 for IERC20;

    IERC20 public immutable gd;
    /// The person this app belongs to: their own wallet, passed in, because GoodBuild's daily contract deploys it.
    address public publisher;
    /// G$ this app holds for people. Never more than its balance.
    uint256 public held;

    event MoneyIn(address indexed from, uint256 amount);
    event MoneyOut(address indexed to, uint256 amount);

    constructor(IERC20 gd_, address publisher_) {
        gd = gd_;
        if (publisher_ != address(0)) _start(publisher_);
    }

    /// Runs only while a pointer to the master is being created: a contract has no code until its creation ends.
    function setUp(address publisher_) external {
        if (address(this).code.length != 0 || publisher_ == address(0)) revert AlreadySetUp();
        _start(publisher_);
    }

    function _start(address publisher_) private {
        publisher = publisher_;
        _begin();
    }

    function _begin() internal virtual {}

    modifier onlyPublisher() {
        if (_msgSender() != publisher) revert NotForThisWallet();
        _;
    }

    function _take(uint256 amount) internal {
        if (amount == 0) revert CheckTheDetails();
        held += amount;
        emit MoneyIn(_msgSender(), amount);
        gd.safeTransferFrom(_msgSender(), address(this), amount);
    }

    function _give(address to, uint256 amount) internal {
        if (amount == 0) return;
        held -= amount;
        emit MoneyOut(to, amount);
        gd.safeTransfer(to, amount);
    }

    function _words(string calldata text) internal pure {
        if (bytes(text).length == 0 || bytes(text).length > 96) revert CheckTheDetails();
    }

    /// Longer writing: a page, a pitch, a message.
    function _long(string calldata text) internal pure {
        if (bytes(text).length == 0 || bytes(text).length > 280) revert CheckTheDetails();
    }

    /// Which records a page holds, newest first: the place after its newest one, and how many it has.
    function _page(uint256 count, uint256 back, uint256 size) internal pure returns (uint256 top, uint256 shown) {
        top = back > count / size ? 0 : count - back * size;
        shown = _min(top, size);
    }

    function _pages(uint256 count, uint256 size) internal pure returns (uint256) { return count == 0 ? 1 : (count + size - 1) / size; }

    function _min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }
}

contract CourtyardSkills7e93 is ERC721, StudioApp {
    using Strings for uint256;

    uint256 public minted;

    constructor(IERC20 gd_, address publisher_) ERC721("", "") StudioApp(gd_, publisher_) {}

    function name() public pure override returns (string memory) { return "Skill Proof"; }
    function symbol() public pure override returns (string memory) { return "PROOF"; }

    function _msgSender() internal view override(Context, GoodBuildContext) returns (address) { return GoodBuildContext._msgSender(); }
    function _msgData() internal view override(Context, GoodBuildContext) returns (bytes calldata) { return GoodBuildContext._msgData(); }
    function _contextSuffixLength() internal view override(Context, GoodBuildContext) returns (uint256) { return GoodBuildContext._contextSuffixLength(); }

    /// The whole NFT is on Celo: its picture and details come from this contract, not from a website.
    function _art(string memory title, string memory line, string memory colour, uint256 id) private pure returns (string memory) {
        string memory image = Base64.encode(abi.encodePacked(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 420"><rect width="320" height="420" rx="24" fill="', colour,
            '"/><circle cx="160" cy="165" r="', (50 + id * 17 % 45).toString(), '" fill="#fff" opacity=".22"/><circle cx="', (90 + id * 53 % 140).toString(),
            '" cy="150" r="34" fill="#fff" opacity=".5"/><g fill="#fff" font-family="sans-serif" text-anchor="middle"><text x="160" y="318" font-size="26" font-weight="700">', title,
            '</text><text x="160" y="350" font-size="17">', line, "</text></g></svg>"));
        return string.concat("data:application/json;base64,", Base64.encode(abi.encodePacked(
            '{"name":"', title, " #", id.toString(), '","description":"', line, '","image":"data:image/svg+xml;base64,', image, '"}')));
    }

    error ItStaysWithYou();

    struct Learner { address who; string name; string work; uint8 step; bool waiting; uint256 certificate; }
    struct Look { uint256 time; uint256 pages; string course; string[4] steps; uint256 prize; uint256 fund; uint256 graduates; Learner me; Learner[] learners; }

    string public course;
    string[4] private steps;
    uint256 public prize;
    uint256 public fund;
    Learner[] private learners;
    mapping(address => uint256) private spot;

    function openCourse(string calldata course_, string calldata one, string calldata two, string calldata three, string calldata four, uint256 prize_) external onlyPublisher {
        if (bytes(course).length != 0) revert AlreadyDone();
        _words(course_); _words(one); _words(two); _words(three); _words(four);
        course = course_;
        steps = [one, two, three, four];
        prize = prize_;
    }

    function addToFund(uint256 amount) external nonReentrant {
        fund += amount;
        _take(amount);
    }

    function joinCourse(string calldata name_) external {
        if (bytes(course).length == 0) revert NotOpenRightNow();
        if (spot[_msgSender()] != 0) revert AlreadyDone();
        _words(name_);
        learners.push(Learner(_msgSender(), name_, "", 0, false, 0));
        spot[_msgSender()] = learners.length;
    }

    function sendWork(string calldata work) external {
        if (spot[_msgSender()] == 0) revert NotForThisWallet();
        _words(work);
        Learner storage learner = learners[spot[_msgSender()] - 1];
        if (learner.step == 4) revert AlreadyDone();
        (learner.work, learner.waiting) = (work, true);
    }

    function checkWork(address who, bool good) external onlyPublisher nonReentrant {
        if (spot[who] == 0 || who == publisher) revert CheckTheDetails();
        Learner storage learner = learners[spot[who] - 1];
        if (!learner.waiting) revert NotOpenRightNow();
        learner.waiting = false;
        if (!good) return;
        if (++learner.step < 4) return;
        learner.certificate = ++minted;
        _mint(who, minted);
        uint256 out = _min(prize, fund);
        fund -= out;
        _give(who, out);
    }

    /// Made once, for one person: a certificate can't be moved, sold or given away.
    function _update(address to, uint256 id, address auth) internal override returns (address from) {
        if (_ownerOf(id) != address(0)) revert ItStaysWithYou();
        return super._update(to, id, auth);
    }

    function tokenURI(uint256 id) public view override returns (string memory) {
        _requireOwned(id);
        return _art("Skill Proof", "All four steps done", "#14532d", id);
    }

    function look(address user, uint256 back) external view returns (Look memory v) {
        (uint256 top, uint256 size) = _page(learners.length, back, 20);
        v.pages = _pages(learners.length, 20);
        v.time = block.timestamp;
        v.course = course;
        v.steps = steps;
        v.prize = prize;
        v.fund = fund;
        v.graduates = minted;
        v.learners = new Learner[](size);
        if (spot[user] != 0) v.me = learners[spot[user] - 1];
        for (uint256 i; i < size; ++i) v.learners[i] = learners[top - 1 - i];
    }
}
