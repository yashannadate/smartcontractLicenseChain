// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

contract LicenseChain {

    struct License {
        uint id;
        string name;
        string issuedTo;
        uint issueDate;
        bool valid;
    }

uint public licenseCount = 0;
mapping(uint => License) public licenses;

event LicenseIssued(uint id, string name, string issuedTo);
event LicenseRevoked(uint id);

    // Issue a new license
function issueLicense(string memory _name, string memory _issuedTo) public {
     licenseCount++;
     licenses[licenseCount] = License(licenseCount, _name, _issuedTo, block.timestamp, true);
     emit LicenseIssued(licenseCount, _name, _issuedTo);
 }

    // Revoke a license
function revokeLicense(uint _id) public {
     require(_id > 0 && _id <= licenseCount, "Invalid License ID");
     licenses[_id].valid = false;
     emit LicenseRevoked(_id);
    }

    // Verify a license
function verifyLicense(uint _id) public view returns (bool) {
     require(_id > 0 && _id <= licenseCount, "Invalid License ID");
     return licenses[_id].valid;
    }

    // Get license details
function getLicense(uint _id) public view returns (uint, string memory, string memory, uint, bool) {
    require(_id > 0 && _id <= licenseCount, "Invalid License ID");
    License memory lic = licenses[_id];
    return (lic.id, lic.name, lic.issuedTo, lic.issueDate, lic.valid);
    }
}
