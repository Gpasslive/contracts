// SPDX-License-Identifier: MIT
pragma solidity 0.8.34;

import { OFT } from "../lib/LayerZero-v2/packages/layerzero-v2/evm/oapp/contracts/oft/OFT.sol";
import { EnforcedOptionParam } from "../lib/LayerZero-v2/packages/layerzero-v2/evm/oapp/contracts/oapp/interfaces/IOAppOptionsType3.sol";

/// @title TENDAR_GPASS_SATELLITE_BASE — Satellite OFT for TENDAR_GPASS_BASE. No mint; supply only via OFT receive. Governance retained.
contract TENDAR_GPASS_SATELLITE_BASE is OFT {
    error GPASS_FeatureDisabled();
    error GPASS_ZeroAddress();
    error GPASS_OwnershipNotRenounceable();

    string private constant _NAME = "GAMEPASS";
    string private constant _SYMBOL = "GPASS";

    constructor(
        address _endpoint,
        address _delegate,
        address _governance
    ) OFT(_NAME, _SYMBOL, _endpoint, _delegate) {
        if (_governance == address(0)) revert GPASS_ZeroAddress();

        if (_governance != msg.sender) {
            transferOwnership(_governance);
        }
    }

    function governance() external view returns (address) {
        return owner();
    }

    function renounceOwnership() public pure override {
        revert GPASS_OwnershipNotRenounceable();
    }

    function _credit(
        address _to,
        uint256 _amountLD,
        uint32 _srcEid
    ) internal override returns (uint256 amountReceivedLD) {
        if (_to == address(0)) revert GPASS_ZeroAddress();
        return super._credit(_to, _amountLD, _srcEid);
    }

    function setEnforcedOptions(EnforcedOptionParam[] calldata) public pure override {
        revert GPASS_FeatureDisabled();
    }

    function setPreCrime(address) public pure override {
        revert GPASS_FeatureDisabled();
    }

    function setMsgInspector(address) public pure override {
        revert GPASS_FeatureDisabled();
    }
}
