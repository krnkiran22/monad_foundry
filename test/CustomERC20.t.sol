// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/CustomERC20.sol";

contract CustomERC20Test is Test {
    CustomERC20 public token;
    address public admin = address(this);
    address public user1 = address(0x1);
    address public user2 = address(0x2);
    address public minter = address(0x3);
    
    function setUp() public {
        token = new CustomERC20("MyToken", "MTK");
        
        // Grant MINTER_ROLE to minter address
        token.grantRole(token.MINTER_ROLE(), minter);
    }
    
    // ============ Constructor Tests ============
    
    function test_InitialState() public view {
        assertEq(token.name(), "MyToken");
        assertEq(token.symbol(), "MTK");
        assertEq(token.totalSupply(), 0);
        assertEq(token.decimals(), 18);
    }
    
    function test_AdminHasDefaultAdminRole() public view {
        assertTrue(token.hasRole(token.DEFAULT_ADMIN_ROLE(), admin));
    }
    
    function test_AdminHasMinterRole() public view {
        assertTrue(token.hasRole(token.MINTER_ROLE(), admin));
    }
    
    // ============ Minting Tests ============
    
    function test_MintByAdmin() public {
        uint256 amount = 1000 * 10**18;
        token.mint(user1, amount);
        
        assertEq(token.balanceOf(user1), amount);
        assertEq(token.totalSupply(), amount);
    }
    
    function test_MintByMinter() public {
        uint256 amount = 500 * 10**18;
        
        vm.prank(minter);
        token.mint(user1, amount);
        
        assertEq(token.balanceOf(user1), amount);
        assertEq(token.totalSupply(), amount);
    }
    
    function test_RevertMintByUnauthorized() public {
        uint256 amount = 1000 * 10**18;
        
        vm.prank(user1);
        vm.expectRevert();
        token.mint(user2, amount);
    }
    
    function testFuzz_Mint(address to, uint256 amount) public {
        vm.assume(to != address(0));
        vm.assume(amount < type(uint256).max / 2);
        
        token.mint(to, amount);
        assertEq(token.balanceOf(to), amount);
    }
    
    // ============ Transfer Tests ============
    
    function test_Transfer() public {
        uint256 amount = 1000 * 10**18;
        token.mint(user1, amount);
        
        vm.prank(user1);
        token.transfer(user2, 300 * 10**18);
        
        assertEq(token.balanceOf(user1), 700 * 10**18);
        assertEq(token.balanceOf(user2), 300 * 10**18);
    }
    
    function test_TransferFrom() public {
        uint256 amount = 1000 * 10**18;
        token.mint(user1, amount);
        
        vm.prank(user1);
        token.approve(user2, 500 * 10**18);
        
        vm.prank(user2);
        token.transferFrom(user1, user2, 300 * 10**18);
        
        assertEq(token.balanceOf(user1), 700 * 10**18);
        assertEq(token.balanceOf(user2), 300 * 10**18);
        assertEq(token.allowance(user1, user2), 200 * 10**18);
    }
    
    function test_RevertTransferInsufficientBalance() public {
        uint256 amount = 100 * 10**18;
        token.mint(user1, amount);
        
        vm.prank(user1);
        vm.expectRevert();
        token.transfer(user2, 200 * 10**18);
    }
    
    // ============ Pause Tests ============
    
    function test_PauseByAdmin() public {
        token.pause();
        assertTrue(token.paused());
    }
    
    function test_UnpauseByAdmin() public {
        token.pause();
        token.unpause();
        assertFalse(token.paused());
    }
    
    function test_RevertPauseByNonAdmin() public {
        vm.prank(user1);
        vm.expectRevert();
        token.pause();
    }
    
    function test_RevertUnpauseByNonAdmin() public {
        token.pause();
        
        vm.prank(user1);
        vm.expectRevert();
        token.unpause();
    }
    
    function test_RevertTransferWhenPaused() public {
        uint256 amount = 1000 * 10**18;
        token.mint(user1, amount);
        
        token.pause();
        
        vm.prank(user1);
        vm.expectRevert("ERC20Pausable: token transfer while paused");
        token.transfer(user2, 100 * 10**18);
    }
    
    function test_TransferAfterUnpause() public {
        uint256 amount = 1000 * 10**18;
        token.mint(user1, amount);
        
        token.pause();
        token.unpause();
        
        vm.prank(user1);
        token.transfer(user2, 100 * 10**18);
        
        assertEq(token.balanceOf(user2), 100 * 10**18);
    }
    
    function test_MintWhenPaused() public {
        token.pause();
        
        uint256 amount = 1000 * 10**18;
        
        // In OpenZeppelin v5, minting is also blocked when paused
        vm.expectRevert("ERC20Pausable: token transfer while paused");
        token.mint(user1, amount);
    }
    
    // ============ Access Control Tests ============
    
    function test_GrantMinterRole() public {
        address newMinter = address(0x4);
        token.grantRole(token.MINTER_ROLE(), newMinter);
        
        assertTrue(token.hasRole(token.MINTER_ROLE(), newMinter));
    }
    
    function test_RevokeMinterRole() public {
        token.revokeRole(token.MINTER_ROLE(), minter);
        
        assertFalse(token.hasRole(token.MINTER_ROLE(), minter));
    }
    
    function test_RevertMintAfterRoleRevoked() public {
        token.revokeRole(token.MINTER_ROLE(), minter);
        
        vm.prank(minter);
        vm.expectRevert();
        token.mint(user1, 1000 * 10**18);
    }
    
    // ============ Edge Cases ============
    
    function test_MintZeroAmount() public {
        token.mint(user1, 0);
        assertEq(token.balanceOf(user1), 0);
    }
    
    function test_TransferZeroAmount() public {
        vm.prank(user1);
        token.transfer(user2, 0);
        assertEq(token.balanceOf(user2), 0);
    }
    
    function test_ApproveAndResetAllowance() public {
        vm.startPrank(user1);
        token.approve(user2, 1000 * 10**18);
        assertEq(token.allowance(user1, user2), 1000 * 10**18);
        
        token.approve(user2, 0);
        assertEq(token.allowance(user1, user2), 0);
        vm.stopPrank();
    }
    
    function test_MultipleMintersCanMint() public {
        address minter2 = address(0x5);
        token.grantRole(token.MINTER_ROLE(), minter2);
        
        vm.prank(minter);
        token.mint(user1, 500 * 10**18);
        
        vm.prank(minter2);
        token.mint(user1, 300 * 10**18);
        
        assertEq(token.balanceOf(user1), 800 * 10**18);
    }
    
    // ============ Event Tests ============
    
    function test_EmitTransferOnMint() public {
        uint256 amount = 1000 * 10**18;
        
        vm.expectEmit(true, true, false, true);
        emit IERC20.Transfer(address(0), user1, amount);
        
        token.mint(user1, amount);
    }
    
    function test_EmitTransferOnTransfer() public {
        uint256 amount = 1000 * 10**18;
        token.mint(user1, amount);
        
        vm.expectEmit(true, true, false, true);
        emit IERC20.Transfer(user1, user2, 100 * 10**18);
        
        vm.prank(user1);
        token.transfer(user2, 100 * 10**18);
    }
    
    function test_EmitPausedEvent() public {
        vm.expectEmit(false, false, false, true);
        emit Pausable.Paused(admin);
        
        token.pause();
    }
    
    function test_EmitUnpausedEvent() public {
        token.pause();
        
        vm.expectEmit(false, false, false, true);
        emit Pausable.Unpaused(admin);
        
        token.unpause();
    }
}
