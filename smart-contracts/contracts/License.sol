// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LicenseChain {

    struct License {
        uint256 id;            // license id
        string businessName;   // business name
        address issuedTo;      // owner wallet
        uint256 issueDate;     // issue time
        uint256 expiryDate;    // expiry time
        bool isValid;          // active or not
        bool exists;           // id check
    }

    address public admin;                  // admin wallet
    uint256 public licenseCount;           // counter
    mapping(uint256 => License) public licenses; // license data

    event LicenseIssued(uint256 id, string name, address to);
    event LicenseRevoked(uint256 id);
    event LicenseRenewed(uint256 id, uint256 newExpiry);
    event OwnershipTransferred(address oldAdmin, address newAdmin);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    constructor() {
        admin = msg.sender;     // set admin
        licenseCount = 100;     // start id
    }

    function issueLicense(string memory _name, address _to) public onlyAdmin {
        require(_to != address(0), "Invalid address");

        licenseCount++;
        licenses[licenseCount] = License(
            licenseCount,
            _name,
            _to,
            block.timestamp,
            block.timestamp + 365 days,
            true,
            true
        );

        emit LicenseIssued(licenseCount, _name, _to);
    }

    function revokeLicense(uint256 _id) public onlyAdmin {
        require(licenses[_id].exists, "Not found");
        require(licenses[_id].isValid, "Already revoked");

        licenses[_id].isValid = false; // deactivate
        emit LicenseRevoked(_id);
    }

    function renewLicense(uint256 _id) public onlyAdmin {
        require(licenses[_id].exists, "Not found");

        licenses[_id].expiryDate = block.timestamp + 365 days; // extend
        licenses[_id].isValid = true;

        emit LicenseRenewed(_id, licenses[_id].expiryDate);
    }

    function verifyLicense(uint256 _id) public view returns (bool) {
        return (
            licenses[_id].exists &&
            licenses[_id].isValid &&
            block.timestamp <= licenses[_id].expiryDate
        );
    }

    function getLicense(uint256 _id) public view returns (
        uint256, string memory, address, uint256, uint256, bool
    ) {
        require(licenses[_id].exists, "Not found");
        License memory l = licenses[_id];
        return (l.id, l.businessName, l.issuedTo, l.issueDate, l.expiryDate, l.isValid);
    }

    function transferOwnership(address _newAdmin) public onlyAdmin {
        require(_newAdmin != address(0), "Invalid admin");
        emit OwnershipTransferred(admin, _newAdmin);
        admin = _newAdmin; // change admin
    }
}
