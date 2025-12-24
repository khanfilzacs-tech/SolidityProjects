// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.5.0
pragma solidity ^0.8.27;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721Enumerable} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Enumerable.sol";
import {ERC721Pausable} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Pausable.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract FilzaToken is ERC721, ERC721Enumerable, ERC721Pausable, Ownable {
    uint256 private _nextTokenId;
    uint256 public maxSupply = 2000;
    bool public publicMintOpen = false;
    bool public allowMintListOpen = false;

    mapping (address => bool) public allowList;

    constructor(address initialOwner)
        ERC721("FilzaToken", "FTK")
        Ownable(initialOwner)
    {}

    function _baseURI() internal pure override returns (string memory) {
        // example IPFS base URI
        return "ipfs://Qmaa6TuP2s9pSKczHF4rwWhTKUdygrrDs8RmYYqCjP3Hye//";
    }

    function pause() public onlyOwner {
        _pause();
    }

    function unpause() public onlyOwner {
        _unpause();
    }

    // Modify the mint windows
    function editMintWindows(bool _publicMintOpen, bool _allowMintListOpen) external onlyOwner {
        publicMintOpen = _publicMintOpen;
        allowMintListOpen = _allowMintListOpen;
    }

    // Allowlist mint (example)
    function allowisMint() public payable {
        require(allowMintListOpen, "AllowList mint closed");
        require(allowList[msg.sender], "You are not in the Allow List");
        require(msg.value == 0.001 ether, "Not enough funds");
        require(totalSupply() < maxSupply, "We sold out");
        internalMint();
    }

    // Public mint
    function publicMint() public payable returns (uint256 tokenId) {
        require(publicMintOpen, "PublicMint Closed");
        require(msg.value == 0.01 ether, "Not enough funds");
        require(totalSupply() < maxSupply, "We sold out");
        tokenId = internalMint();
    }
    // Populate the AllowList
    function setAllowList(address[] calldata addresses) external onlyOwner{
        for(uint256 i = 0; i < addresses.length; i++){
            allowList[addresses[i]] = true;
        }
    }
    //Clean the code
    function internalMint() internal returns (uint256) {
        require(totalSupply() < maxSupply, "We sold out");
        uint256 tokenId = _nextTokenId++;
        _safeMint(msg.sender, tokenId);
        return tokenId;

    }

    // The following functions are overrides required by Solidity.

    // NOTE: Depending on OZ version, these overrides might be required.
    // They simply call the parent implementations.
    // If not needed for your version or logic, you can remove them.

    /**
     * @dev Override required by Solidity for multiple inheritance.
     * If overriding ownerOf or such, use _increaseBalance etc as per docs.
     */
    function _update(address to, uint256 tokenId, address auth)
        internal
        override(ERC721, ERC721Enumerable, ERC721Pausable)
        returns (address)
    {
        return super._update(to, tokenId, auth);
    }

    function _increaseBalance(address account, uint128 value)
        internal
        override(ERC721, ERC721Enumerable)
    {
        super._increaseBalance(account, value);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721Enumerable)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
